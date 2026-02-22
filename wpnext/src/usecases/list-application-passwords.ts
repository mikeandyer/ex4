import type {
  ListApplicationPasswordsService,
  ListApplicationPasswordsCommand,
  ListApplicationPasswordsResult,
} from '../services/application-passwords';

export interface ListApplicationPasswordsDeps {
  listApplicationPasswordsService: ListApplicationPasswordsService;
}

export class ListApplicationPasswordsUseCase {
  constructor(private readonly deps: ListApplicationPasswordsDeps) {}

  async execute(
    command: ListApplicationPasswordsCommand,
  ): Promise<ListApplicationPasswordsResult> {
    return this.deps.listApplicationPasswordsService.execute(command);
  }
}
