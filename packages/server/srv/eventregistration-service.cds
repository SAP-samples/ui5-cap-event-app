using {sap.ui5.eventregistration as my} from '../db/schema';

service EventRegistrationService @(requires:'authenticated-user')  {
  entity Person @(restrict : [
    {
      grant : [   // Some privileges cannot be assigned with a dynamic "where" condition (or do not need to be)
        'CREATE',
        'NEW',    // for creating a draft from scratch
        'EDIT',   // for creating a draft from an existing element
        'PATCH',  // for modifying fields in a draft
        'SAVE'    // for persisting a draft into a real data element
      ],
      to : 'Employee'
    },
    {
      grant : [
        'READ',
        'UPDATE'
      ],
      to : 'Employee',
      where : 'Email = $user.id' // users can only see and modify their own data
    },
    {
      grant : [
        'READ',
        'WRITE' // includes CREATE, UPDATE, DELETE, and all draft mode privileges
      ],
      to : 'Admin'
    }
  ]) as projection on my.Person;
  
  // Restrictions are not inherited by composition children exposed as separate entity sets,
  // so FamilyMember needs its own restrictions, checking ownership via the parent Person
  entity FamilyMember @(restrict : [
    {
      grant : [
        'READ',
        'WRITE'
      ],
      to : 'Employee',
      where : 'MainPerson.Email = $user.id' // users can only see and modify family members of their own registration
    },
    {
      grant : [
        'READ',
        'WRITE'
      ],
      to : 'Admin'
    }
  ]) as projection on my.FamilyMember;
}

// The e-mail address identifies the owner of a registration (see the "where" conditions above).
// It is set on server side from the logged-in user (see eventregistration-service.js) and must
// not be changed by clients, otherwise users could hand over their data to someone else.
annotate EventRegistrationService.Person with {
  Email @readonly;
}
