#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  let loc=if meta.lang_code=="es"{1}else if meta.lang_code=="pt"{2}else if meta.lang_code=="fr"{3}else if meta.lang_code=="ar"{4}else{0}
  let lex=(
    "Abstract": ("Abstract", "Resumen", "Resumo", "Résumé", "الملخص"),
    "Objectives": ("Objectives", "Objetivos", "Objetivos", "Objectifs", "الأهداف"),
    "Background": ("Background", "Antecedentes", "Contexto", "Contexte", "الخلفية"),
    "Aims": ("Aim(s)", "Objetivos", "Objetivos", "Objectif(s)", "الأهداف"),
    "Methods": ("Methods", "Métodos", "Métodos", "Méthodes", "الطرق"),
    "Results": ("Results", "Resultados", "Resultados", "Résultats", "النتائج"),
    "Conclusions": ("Conclusions", "Conclusiones", "Conclusões", "Conclusion", "الاستنتاجات"),
    "Conclusion": ("Conclusion", "Conclusiones", "Conclusão", "Conclusion", "الخلاصة"),
    "Keywords": ("Keywords", "Palabras clave", "Palavras-chave", "Mots-clés", "الكلمات المفتاحية"),
    "Introduction": ("Introduction", "Introducción", "Introdução", "Introduction", "المقدمة"),
    "Material and Methods": ("Materials and methods", "Materiales y métodos", "Materiais e métodos", "Matériel et méthodes", "المواد والطرق"),
    "Discussion": ("Discussion", "Discusión", "Discussão", "Discussion", "المناقشة"),
    "Limitations of the Study": ("Study limitations", "Limitaciones del estudio", "Limitações do estudo", "Limites de l’étude", "محدوديات الدراسة"),
    "Ethical approval": ("Ethics approval", "Aprobación ética", "Aprovação ética", "Approbation éthique", "الموافقة الأخلاقية"),
    "Informed consent": ("Informed consent", "Consentimiento informado", "Consentimento informado", "Consentement éclairé", "الموافقة المستنيرة"),
    "Statistics": ("Statistics", "Estadística", "Estatística", "Statistiques", "الإحصاء"),
    "AI in the research": ("Use of AI in methods", "Uso de IA en los métodos", "Uso de IA nos métodos", "Utilisation de l’IA dans les méthodes", "استخدام الذكاء الاصطناعي في الطرق"),
    "Trial registration": ("Trial registration", "Registro del ensayo", "Registro do ensaio", "Enregistrement de l’essai", "تسجيل التجربة"),
    "References": ("References", "Referencias", "Referências", "Références", "المراجع"),
    "Funding": ("Funding", "Financiamiento", "Financiamento", "Financement", "التمويل"),
    "Acknowledgments": ("Acknowledgments", "Agradecimientos", "Agradecimentos", "Remerciements", "الشكر والتقدير"),
    "Declaration of competing interests": ("Competing interests", "Conflictos de intereses", "Conflitos de interesses", "Conflits d’intérêts", "تضارب المصالح"),
    "Author contributions": ("Author contributions", "Contribuciones de los autores", "Contribuições dos autores", "Contributions des auteurs", "مساهمات المؤلفين"),
    "AI disclosure": ("Declaration of AI use", "Declaración de uso de IA", "Declaração de uso de IA", "Déclaration d’utilisation de l’IA", "الإفصاح عن استخدام الذكاء الاصطناعي"),
    "Data availability": ("Data availability", "Disponibilidad de datos", "Disponibilidade de dados", "Disponibilité des données", "إتاحة البيانات"),
    "Figure": ("Figure", "Figura", "Figura", "Figure", "الشكل"),
    "Table": ("Table", "Cuadro", "Quadro", "Tableau", "الجدول"),
    "Figure legends": ("Figure legends", "Leyendas de figuras", "Legendas das figuras", "Légendes des figures", "شروح الأشكال"),
    "Appendix": ("Appendix", "Apéndice", "Apêndice", "Annexe", "الملحق"),
    "Supplementary material": ("Supplementary material", "Material suplementario", "Material suplementar", "Matériel supplémentaire", "المواد التكميلية"),
    "Cover letter": ("Cover letter", "Carta de presentación", "Carta de apresentação", "Lettre de présentation", "خطاب التقديم"),
    "Corresponding author": ("Corresponding author", "Autor de correspondencia", "Autor correspondente", "Auteur correspondant", "المؤلف المراسل"),
    "Email": ("Email", "Correo electrónico", "E-mail", "Courriel", "البريد الإلكتروني"),
    "Address": ("Address", "Dirección", "Endereço", "Adresse", "العنوان"),
    "Telephone": ("Telephone", "Teléfono", "Telefone", "Téléphone", "الهاتف"),
    "Academic degrees": ("Academic degrees", "Grados académicos", "Graus acadêmicos", "Diplômes universitaires", "الدرجات العلمية"),
    "Additional author contacts": ("Additional author contacts", "Contacto adicional de autores", "Contatos adicionais dos autores", "Autres coordonnées", "بيانات اتصال إضافية"),
    "no_conflict": ("The authors declare that there is no conflict of interest.", "Los autores declaran que no existe conflicto de intereses.", "Os autores declaram não haver conflitos de interesses.", "Les auteurs déclarent ne pas avoir de conflit d’intérêts.", "يقر المؤلفون بعدم وجود تضارب في المصالح."),
    "no_fund": ("No funding was received.", "No se recibió financiamiento.", "Não foi recebido financiamento.", "Aucun financement n’a été reçu.", "لم يتم الحصول على تمويل."),
    "no_ai": ("No AI tools were used in preparing this manuscript.", "No se utilizaron herramientas de IA para preparar este manuscrito.", "Não foram utilizadas ferramentas de IA na preparação deste manuscrito.", "Aucun outil d’IA n’a été utilisé pour préparer ce manuscrit.", "لم تُستخدم أدوات الذكاء الاصطناعي في إعداد هذه المخطوطة."),
    "cover": ("The cover letter and author information are supplied separately. Choose Cover letter.", "La carta de presentación y la información de autoría se entregan por separado. Seleccione Carta de presentación.", "A carta de apresentação e as informações de autoria são enviadas separadamente. Selecione Carta de apresentação.", "La lettre de présentation et les renseignements sur les auteurs sont fournis séparément. Choisissez Lettre de présentation.", "يُقدَّم خطاب التقديم وبيانات المؤلفين منفصلين. اختر خطاب التقديم."),
    "forbidden": ("EMHJ does not publish supplementary material. Open Complete review copy to review this content and remove it or incorporate it into the main manuscript before submission.", "EMHJ no publica material suplementario. Abra la copia completa para revisar este contenido y eliminarlo o incorporarlo al manuscrito principal.", "EMHJ não publica material suplementar. Abra a cópia completa para revisar este conteúdo e removê-lo ou incorporá-lo ao manuscrito principal.", "L’EMHJ ne publie pas de matériel supplémentaire. Ouvrez la copie intégrale pour vérifier ce contenu, puis retirez-le ou intégrez-le au manuscrit principal avant la soumission.", "لا تنشر المجلة مواد تكميلية. افتح النسخة الكاملة للمراجعة للاطلاع على هذا المحتوى ثم احذفه أو ادمجه في المخطوطة الرئيسية قبل التقديم."),
  )
  let l(k)=lex.at(k).at(loc)
  let side=if loc==4{right}else{left}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,dir:if loc==4{rtl}else{ltr},top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set align(side)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(side,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(side,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#if h.level>=3{emph(h.body)}else{h.body}]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[#l("Figure")])
  show figure.where(kind:table):set figure(supplement:[#l("Table")],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(side)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{side+top},inset:(x:5pt,y:5pt))
  show table.cell:set text(size:12pt)
  show table.cell:set footnote(numbering:"a")
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(side,strong(value)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{l("no_conflict")}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{l("no_fund")}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,[#l("References")])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let ai-note=if not named{s("ai-declaration-blind")}else{s("ai-declaration")}
  let ai-value=if has(ai-note){ai-note}else if g("ai_status")=="none"{l("no_ai")}
  let title-page()={
    title()
    if named{
      let degrees=if has(g("author_degrees")){g("author_degrees").split(regex(";\s*"))}else{()}
      if authors.len()>0{
        authors.enumerate().map(((i,a))=>[#a.name#if degrees.len()==authors.len() and has(degrees.at(i)){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([; ])
        parbreak()
      }
      if degrees.len()!=authors.len(){pair([#l("Academic degrees")],g("author_degrees"))}
      if has(g("arabic_author_names")){set text(lang:"ar",dir:rtl);align(right,[*أسماء المؤلفين بالعربية:* #g("arabic_author_names")]);parbreak()}
      if has(g("english_author_names")){set text(lang:"en",dir:ltr);align(left,[*English author names:* #g("english_author_names")]);parbreak()}
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([#l("Corresponding author")],a.name);pair([#l("Email")],a.at("email",default:""));pair([ORCID],a.at("orcid",default:""))}
      pair([#l("Address")],g("correspondence_address"))
      pair([#l("Telephone")],g("correspondence_phone"))
      if has(g("correspondence_email")) and not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair([#l("Email")],g("correspondence_email"))}
      for a in authors.filter(a=>not a.at("corresponding",default:false) and has(a.at("orcid",default:""))){pair([ORCID — #a.name],a.at("orcid",default:""))}
      field([#l("Additional author contacts")],s("author-contacts"))

    }
  }
  let abstracts()={
    let groups=(("Background","abstract-background"),("Aims","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))){
      heading(numbering:none,[#l("Abstract")])
      if has(s("abstract")){s("abstract");parbreak()}
      for (key,k) in groups{pair(l(key),s(k))}
    }
    if meta.keywords_list.len()>0{pair(l("Keywords"),meta.keywords_list.join("; "))}
    if has(s("abstract-en")) or groups.any(v=>has(s(v.last().replace("abstract-","abstract-en-")))){
      set text(lang:"en",dir:ltr)
      set align(left)
      show heading.where(level:1):h=>block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,h.body))
      heading(numbering:none,[Abstract (English)])
      s("abstract-en")
      for (key,k) in groups{pair(lex.at(key).first(),s(k.replace("abstract-","abstract-en-")))}
    }
  }
  let sections()={
    set par(first-line-indent:0pt,spacing:lead)
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=(([#l("Background")],"introduction",([Introduction],[#l("Introduction")],[#l("Background")])),([#l("Material and Methods")],"methods",([Patients and Methods],[Materials and Methods],[#l("Material and Methods")],[#l("Methods")],[Method])),([#l("Results")],"results",([#l("Results")],)),([#l("Discussion")],"discussion",([#l("Discussion")],)),([#l("Limitations of the Study")],"limitations",([#l("Limitations of the Study")],[Study Limitations],[Limitations])),([#l("Conclusion")],"conclusion",([#l("Conclusion")],[#l("Conclusions")])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and (e.body in d.at(2) or e.body==d.first())))
    let disclosures()={
      field([#l("Ethical approval")],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
      field([#l("Informed consent")],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
      field([#l("Statistics")],s("statistics"),level:2)
      field([#l("AI in the research")],s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}),level:2)
      pair([#l("Trial registration")],g("trial_registration"))
    }
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    field(l("Objectives"),s("objectives"))
    for i in range(2){
      if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    let emitted=()
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      let group=idx.position(v=>v==i)
      if group!=none and group>2{
        for n in range(2,group){if idx.at(n)==none and n not in emitted{field(groups.at(n).first(),s(groups.at(n).at(1)));emitted.push(n)}}
      }
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    parbreak()
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none and i not in emitted{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let supplement(appendix-only:false)={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #[#l("Appendix")] #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[#l("Appendix")])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#[#l("Appendix")]]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("A.1",letter,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field([#l("Supplementary material")],s("supplementary"))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{title(value:l("Cover letter"));title-page();if named{field(l("Cover letter"),s("cover-letter"))}}
  else{
    title-page()
    abstracts()
    sections()
    s("tables")
    s("figures")
    field(l("AI disclosure"),ai-value)
    field(l("Data availability"),s(if named{"data-availability"}else{"data-availability-blind"}))
    if named{field(l("Acknowledgments"),s("acknowledgements"));field(l("Funding"),fund);field(l("Author contributions"),s("author-contributions"))}
    else if g("funding_status")=="none" and not has(s("funding")){field(l("Funding"),fund)}
    field(l("Declaration of competing interests"),conflict-value)
    field(l("Figure legends"),s("figure-legends"))
    refs()
    if mode=="complete"{supplement();if named{field(l("Cover letter"),s("cover-letter"))}}
    else if ("appendix","supplementary").any(k=>has(s(k))){l("forbidden");parbreak()}
    if mode=="main" and named and has(s("cover-letter")){l("cover");parbreak()}
  }
}
