import { Args, ID, Mutation, Query, Resolver } from "@nestjs/graphql";
import { AppService } from "./app.service";
import { CreateUserInput, Healthcheck, User } from "./app.types";

@Resolver()
export class AppResolver {
  constructor(private readonly appService: AppService) {}

  @Query(() => Healthcheck)
  healthcheck(): Healthcheck {
    return this.appService.healthcheck();
  }

  @Query(() => User)
  user(@Args("id", { type: () => ID }) id: string): User {
    return this.appService.getUser(id);
  }

  @Mutation(() => User)
  createUser(@Args("input") input: CreateUserInput): User {
    return this.appService.createUser(input);
  }
}
