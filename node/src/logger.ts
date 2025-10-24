export type LogLevel = "info" | "debug" | "error";

export class Logger {
  constructor(private readonly verbose: boolean) {}

  info(message: string): void {
    console.log(message);
  }

  debug(message: string): void {
    if (this.verbose) {
      console.debug(message);
    }
  }

  error(message: string, error?: unknown): void {
    if (error) {
      console.error(message, error);
    } else {
      console.error(message);
    }
  }
}
