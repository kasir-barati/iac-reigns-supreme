import { readFileSync } from "node:fs";
import { join } from "node:path";
import { Injectable, NotFoundException } from "@nestjs/common";
import { v4 as uuid } from "uuid";
import { CreateUserInput, Healthcheck, User } from "./app.types";

@Injectable()
export class AppService {
  private readonly users = new Map<string, User>();

  // package.json is copied into the final image (see Dockerfile), so it is
  // reachable at runtime relative to process.cwd().
  private readonly version = (() => {
    try {
      const pkg = JSON.parse(
        readFileSync(join(process.cwd(), "package.json"), "utf-8"),
      );
      return pkg.version as string;
    } catch {
      return "0.0.0";
    }
  })();

  healthcheck(): Healthcheck {
    return { version: this.version, ready: true };
  }

  createUser(input: CreateUserInput): User {
    const user: User = { id: uuid(), ...input };
    this.users.set(user.id, user);
    return user;
  }

  getUser(id: string): User {
    const user = this.users.get(id);
    if (!user) throw new NotFoundException(`user ${id} not found`);
    return user;
  }
}
