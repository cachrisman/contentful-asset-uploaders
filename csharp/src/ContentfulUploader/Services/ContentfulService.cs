using System;
using System.IO;
using System.Threading.Tasks;
using Contentful.CMA.Sdk;
using Contentful.CMA.Sdk.Models;
using ContentfulUploader.Models;

namespace ContentfulUploader.Services;

public class ContentfulService
{
    private readonly string _spaceId;
    private readonly string _environmentId;
    private readonly string _accessToken;

    public ContentfulService(string spaceId, string environmentId, string accessToken)
    {
        _spaceId = spaceId;
        _environmentId = environmentId;
        _accessToken = accessToken;
    }

    public async Task<UploadResult> UploadFileAsync(FileInfo file, bool publish = true)
    {
        try
        {
            var client = new ContentfulManagementClient(_accessToken);
            var space = await client.GetSpaceAsync(_spaceId);
            var environment = await space.GetEnvironmentAsync(_environmentId);

            // Read file content
            var fileContent = await File.ReadAllBytesAsync(file.Path);

            // Create upload
            var upload = await environment.CreateUploadAsync(fileContent);

            // Create asset
            var asset = await environment.CreateAssetAsync(
                new Asset
                {
                    Fields = new AssetFields
                    {
                        Title = new Dictionary<string, string> { { _environmentId, file.Name } },
                        File = new Dictionary<string, AssetFile>
                        {
                            {
                                _environmentId,
                                new AssetFile
                                {
                                    FileName = file.Name,
                                    ContentType = file.MimeType,
                                    UploadFrom = new Link
                                    {
                                        Sys = new SystemProperties
                                        {
                                            Type = "Link",
                                            LinkType = "Upload",
                                            Id = upload.Sys.Id
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            );

            // Process and publish asset
            var processedAsset = await asset.ProcessForAllLocalesAsync();
            var publishedAsset = publish ? await processedAsset.PublishAsync() : processedAsset;

            return new UploadResult
            {
                Success = true,
                AssetId = publishedAsset.Sys.Id,
                Url = publishedAsset.Fields.File[_environmentId]?.Url,
                File = file.Path,
                Size = file.Size,
                Status = UploadStatus.Success
            };
        }
        catch (Exception ex)
        {
            return new UploadResult
            {
                Success = false,
                Error = ex.Message,
                File = file.Path,
                Size = file.Size,
                Status = UploadStatus.Failed
            };
        }
    }
}