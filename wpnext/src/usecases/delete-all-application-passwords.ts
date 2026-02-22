import type {
  DeleteAllApplicationPasswordsService,
  DeleteAllApplicationPasswordsCommand,
} from '../services/application-passwords';

export interface DeleteAllApplicationPasswordsDeps {
  deleteAllApplicationPasswordsService: DeleteAllApplicationPasswordsService;
}

export interface DeleteAllApplicationPasswordsResult {
  deleted: boolean;
  count: number;
}

export class DeleteAllApplicationPasswordsUseCase {
  constructor(private readonly deps: DeleteAllApplicationPasswordsDeps) {}

  async execute(
    command: DeleteAllApplicationPasswordsCommand,
  ): Promise<DeleteAllApplicationPasswordsResult> {
    const result = await this.deps.deleteAllApplicationPasswordsService.execute(command);
    return { deleted: true, count: result.count };
  }
}
