import { Controller, Get, Param } from "@nestjs/common";
import { ApiOkResponse, ApiTags } from "@nestjs/swagger";
import { User } from "./user.dto";
import { UsersService } from "./users.service";

@ApiTags("users")
@Controller("users")
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get()
  @ApiOkResponse({ type: [User] })
  list(): User[] {
    return this.usersService.list();
  }

  @Get(":id")
  @ApiOkResponse({ type: User })
  get(@Param("id") id: string): User {
    return this.usersService.get(id);
  }
}
