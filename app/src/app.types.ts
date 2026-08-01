import { ObjectType, Field, ID, InputType } from "@nestjs/graphql";

@ObjectType()
export class User {
  @Field(() => ID)
  id!: string;

  @Field()
  name!: string;

  @Field()
  email!: string;
}

@ObjectType()
export class Healthcheck {
  @Field()
  version!: string;

  @Field()
  ready!: boolean;
}

@InputType()
export class CreateUserInput {
  @Field()
  name!: string;

  @Field()
  email!: string;
}
