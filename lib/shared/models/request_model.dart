enum RequestState { open, approved, closed, cancelled }

extension RequestStateExt on RequestState {
  String get label => switch (this) {
    RequestState.open => 'Open',
    RequestState.approved => 'Approved',
    RequestState.closed => 'Closed',
    RequestState.cancelled => 'Cancelled',
  };
}

class ServiceRequest {
  final String id;
  final String number;
  final String requestedBy;
  final String description;
  final RequestState state;
  final DateTime openedAt;
  final DateTime? closedAt;

  const ServiceRequest({
    required this.id,
    required this.number,
    required this.requestedBy,
    required this.description,
    required this.state,
    required this.openedAt,
    this.closedAt,
  });

  ServiceRequest copyWith({RequestState? state, DateTime? closedAt}) {
    return ServiceRequest(
      id: id, number: number, requestedBy: requestedBy,
      description: description,
      state: state ?? this.state,
      openedAt: openedAt,
      closedAt: closedAt ?? this.closedAt,
    );
  }
}

enum RitmState { open, approved, workInProgress, closedComplete, closedIncomplete, cancelled }

extension RitmStateExt on RitmState {
  String get label => switch (this) {
    RitmState.open => 'Open',
    RitmState.approved => 'Approved',
    RitmState.workInProgress => 'Work in Progress',
    RitmState.closedComplete => 'Closed Complete',
    RitmState.closedIncomplete => 'Closed Incomplete',
    RitmState.cancelled => 'Cancelled',
  };
}

class RequestedItem {
  final String id;
  final String number;
  final String requestId;
  final String catalogItemId;
  final String catalogItemName;
  final RitmState state;
  final String assignmentGroup;
  final String? assignedTo;
  final Map<String, String> variables;
  final DateTime openedAt;
  final DateTime? closedAt;

  const RequestedItem({
    required this.id,
    required this.number,
    required this.requestId,
    required this.catalogItemId,
    required this.catalogItemName,
    required this.state,
    required this.assignmentGroup,
    this.assignedTo,
    required this.variables,
    required this.openedAt,
    this.closedAt,
  });

  RequestedItem copyWith({RitmState? state, String? assignedTo, DateTime? closedAt}) {
    return RequestedItem(
      id: id, number: number, requestId: requestId,
      catalogItemId: catalogItemId, catalogItemName: catalogItemName,
      state: state ?? this.state,
      assignmentGroup: assignmentGroup,
      assignedTo: assignedTo ?? this.assignedTo,
      variables: variables, openedAt: openedAt,
      closedAt: closedAt ?? this.closedAt,
    );
  }
}

enum SCTaskState { open, workInProgress, closedComplete, closedIncomplete, cancelled }

extension SCTaskStateExt on SCTaskState {
  String get label => switch (this) {
    SCTaskState.open => 'Open',
    SCTaskState.workInProgress => 'Work in Progress',
    SCTaskState.closedComplete => 'Closed Complete',
    SCTaskState.closedIncomplete => 'Closed Incomplete',
    SCTaskState.cancelled => 'Cancelled',
  };
}

class SCTask {
  final String id;
  final String number;
  final String ritmId;
  final String shortDescription;
  final SCTaskState state;
  final String assignmentGroup;
  final String? assignedTo;
  final DateTime openedAt;
  final DateTime? closedAt;

  const SCTask({
    required this.id,
    required this.number,
    required this.ritmId,
    required this.shortDescription,
    required this.state,
    required this.assignmentGroup,
    this.assignedTo,
    required this.openedAt,
    this.closedAt,
  });

  SCTask copyWith({SCTaskState? state, String? assignedTo, DateTime? closedAt}) {
    return SCTask(
      id: id, number: number, ritmId: ritmId,
      shortDescription: shortDescription,
      state: state ?? this.state,
      assignmentGroup: assignmentGroup,
      assignedTo: assignedTo ?? this.assignedTo,
      openedAt: openedAt,
      closedAt: closedAt ?? this.closedAt,
    );
  }
}
