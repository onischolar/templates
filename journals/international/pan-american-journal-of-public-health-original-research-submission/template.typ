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
  let loc=if meta.lang_code=="es"{1}else if meta.lang_code=="pt"{2}else{0}
  let lex=(
    "Abstract": ("Abstract", "Resumen", "Resumo", "Résumé", "الملخص"),
    "Objectives": ("Objectives", "Objetivos", "Objetivos", "Objectifs", "الأهداف"),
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
    "Financial support": ("Financial support", "Financiamiento", "Financiamento", "Financement", "الدعم المالي"),
    "Acknowledgments": ("Acknowledgments", "Agradecimientos", "Agradecimentos", "Remerciements", "الشكر والتقدير"),
    "Declaration of competing interests": ("Competing interests", "Conflictos de intereses", "Conflitos de interesses", "Conflits d’intérêts", "تضارب المصالح"),
    "Author contributions": ("Author contributions", "Contribuciones de los autores", "Contribuições dos autores", "Contributions des auteurs", "مساهمات المؤلفين"),
    "AI disclosure": ("Declaration of AI use", "Declaración de uso de IA", "Declaração de uso de IA", "Déclaration d’utilisation de l’IA", "الإفصاح عن استخدام الذكاء الاصطناعي"),
    "Data availability": ("Data availability", "Disponibilidad de datos", "Disponibilidade de dados", "Disponibilité des données", "إتاحة البيانات"),
    "Figure": ("Figure", "Figura", "Figura", "Figure", "الشكل"),
    "Table": ("Table", "Cuadro", "Quadro", "Tableau", "الجدول"),
    "Unnumbered table": ("Unnumbered table", "Cuadro sin número", "Quadro sem número", "Tableau non numéroté", "جدول غير مرقم"),
    "Figure legends": ("Figure legends", "Leyendas de figuras", "Legendas das figuras", "Légendes des figures", "شروح الأشكال"),
    "Appendix": ("Appendix", "Apéndice", "Apêndice", "Annexe", "الملحق"),
    "Supplementary material": ("Supplementary material", "Material suplementario", "Material suplementar", "Matériel supplémentaire", "المواد التكميلية"),
    "Cover letter": ("Cover letter", "Carta de presentación", "Carta de apresentação", "Lettre de présentation", "خطاب التقديم"),
    "Corresponding author": ("Corresponding author", "Autor de correspondencia", "Autor correspondente", "Auteur correspondant", "المؤلف المراسل"),
    "Email": ("Email", "Correo electrónico", "E-mail", "Courriel", "البريد الإلكتروني"),
    "Address": ("Address", "Dirección", "Endereço", "Adresse", "العنوان"),
    "Telephone": ("Telephone", "Teléfono", "Telefone", "Téléphone", "الهاتف"),
    "Additional author contacts": ("Additional author contacts", "Contacto adicional de autores", "Contatos adicionais dos autores", "Autres coordonnées", "بيانات اتصال إضافية"),
    "no_conflict": ("The authors declare that there is no conflict of interest.", "Los autores declaran que no existe conflicto de intereses.", "Os autores declaram não haver conflitos de interesses.", "Les auteurs déclarent ne pas avoir de conflit d’intérêts.", "يقر المؤلفون بعدم وجود تضارب في المصالح."),
    "no_fund": ("No funding was received.", "No se recibió financiamiento.", "Não foi recebido financiamento.", "Aucun financement n’a été reçu.", "لم يتم الحصول على تمويل."),
    "no_ai": ("No AI tools were used in preparing this manuscript.", "No se utilizaron herramientas de IA para preparar este manuscrito.", "Não foram utilizadas ferramentas de IA na preparação deste manuscrito.", "Aucun outil d’IA n’a été utilisé pour préparer ce manuscrit.", "لم تُستخدم أدوات الذكاء الاصطناعي في إعداد هذه المخطوطة."),
    "separate_table": ("is submitted separately in editable format. Choose Separate tables to view it.", "se presenta por separado en formato editable. Seleccione Cuadros separados para verlo.", "é enviado separadamente em formato editável. Selecione Quadros separados para visualizá-lo.", "est soumis séparément au format modifiable. Choisissez Tableaux séparés.", "يُقدَّم منفصلاً بصيغة قابلة للتحرير. اختر الجداول المنفصلة لعرضه."),
    "separate_figure": ("is submitted separately in its original editable format. Choose Separate figures to view it.", "se presenta por separado en su formato editable original. Seleccione Figuras separadas para verla.", "é enviada separadamente no formato editável original. Selecione Figuras separadas para visualizá-la.", "est soumise séparément au format modifiable original. Choisissez Figures séparées.", "يُقدَّم منفصلاً في صيغته الأصلية القابلة للتحرير. اختر الأشكال المنفصلة لعرضه."),
    "blind": ("To submit the blinded manuscript, turn on anonymous review and export Main manuscript.", "Para enviar el manuscrito anónimo, active la revisión anónima y exporte el manuscrito principal.", "Para enviar o manuscrito anônimo, ative a revisão anônima e exporte o manuscrito principal.", "Pour soumettre le manuscrit anonyme, activez l’évaluation anonyme et exportez le manuscrit principal.", "لتقديم المخطوطة مجهّلة الهوية، فعّل المراجعة المجهّلة وصدّر المخطوطة الرئيسية."),
    "cover": ("The cover letter and author information are supplied separately. Choose Cover letter.", "La carta de presentación y la información de autoría se entregan por separado. Seleccione Carta de presentación.", "A carta de apresentação e as informações de autoria são enviadas separadamente. Selecione Carta de apresentação.", "La lettre de présentation et les renseignements sur les auteurs sont fournis séparément. Choisissez Lettre de présentation.", "يُقدَّم خطاب التقديم وبيانات المؤلفين منفصلين. اختر خطاب التقديم."),
    "separate_supp": ("Supplementary material is supplied separately. Choose Supplementary material.", "El material suplementario se presenta por separado. Seleccione Material suplementario.", "O material suplementar é enviado separadamente. Selecione Material suplementar.", "Le matériel supplémentaire est fourni séparément. Choisissez Matériel supplémentaire.", "تُقدَّم المواد التكميلية منفصلةً. اختر المواد التكميلية."),
  )
  let l(k)=lex.at(k).at(loc)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:if g("font_family")=="sans"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif},size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#if h.level>=3{emph(h.body)}else{h.body}]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[#l("Figure")])
  show figure.where(kind:table):set figure(supplement:[#l("Table")],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set footnote(numbering:"a")
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(left,strong(value)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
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
      for a in authors{
        pair(a.name,units(a).join([; ]))
        if units(a).len()==0{a.name;parbreak()}
        pair([ORCID],a.at("orcid",default:""))
        if a.at("corresponding",default:false){pair([#l("Email")],a.at("email",default:""))}
      }
      pair(l("Corresponding author"),authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.name).join([; ]))
      pair(l("Address"),g("correspondence_address"))
      pair(l("Telephone"),g("correspondence_phone"))
      pair(l("Email"),g("correspondence_email"))
      field([#l("Additional author contacts")],s("author-contacts"))
      field([#l("Acknowledgments")],s("acknowledgements"))
      field([#l("Financial support")],fund)
      field([#l("Declaration of competing interests")],conflict-value)
      field([#l("Author contributions")],s("author-contributions"))
      field([#l("AI disclosure")],ai-value)
    }
  }
  let abstracts()={
    show footnote:f=>[#f.body #("Footnotes are not accepted in the abstract.", "No se admiten notas al pie en el resumen.", "Não se aceitam notas de rodapé no resumo.", "", "").at(loc)]
    let groups=(("Objectives","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-background")){
      heading(numbering:none,[#l("Abstract")])
      if has(s("abstract")){s("abstract");parbreak()}
      let obj=if has(s("abstract-background")){[#s("abstract-background") #if has(s("abstract-objective")){s("abstract-objective")}]}else{s("abstract-objective")}
      pair(l("Objectives"),obj)
      for (key,k) in groups.slice(1){pair(l(key),s(k))}
    }
    pair(l("Trial registration"),g("trial_registration"))
    if meta.keywords_list.len()>0{pair(l("Keywords"),meta.keywords_list.join("; "))}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=(([#l("Introduction")],"introduction",([#l("Introduction")],)),([#l("Material and Methods")],"methods",([Patients and Methods],[Materials and Methods],[#l("Material and Methods")],[#l("Methods")],[Method])),([#l("Results")],"results",([#l("Results")],)),([#l("Discussion")],"discussion",([#l("Discussion")],)),([#l("Limitations of the Study")],"limitations",([#l("Limitations of the Study")],[Study Limitations],[Limitations])),([#l("Conclusion")],"conclusion",([#l("Conclusion")],[#l("Conclusions")])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and (e.body in d.at(2) or e.body==d.first())))
    let disclosures()={
      field([#l("Ethical approval")],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
      field([#l("Informed consent")],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
      field([#l("Statistics")],s("statistics"),level:2)
      field([#l("AI in the research")],s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}),level:2)
    }
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for i in range(2){
      if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if kind==table{l("separate_table")}else{l("separate_figure")}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[#l("Table")],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(above:6pt,[#[#l("Unnumbered table")] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<local-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("tables","figures") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 or mode=="complete"{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{
        cap
          counter("local-table-notes").update(0)
          context {
            {show footnote:f=>{
              counter("local-table-notes").step()
              context {let mark=numbering("a",counter("local-table-notes").get().first())
                [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<local-table-note>]}
            };p.body}
            if p.note!=none{block(p.note)}
            context for item in query(<local-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
          }
      }
      else{align(center,p.body);cap}
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let supplement()={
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
    field([#l("Supplementary material")],s("supplementary"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{title(value:l("Cover letter"));title-page();if named{field(l("Cover letter"),s("cover-letter"))}}
  else if mode=="supplement"{set page(numbering:none);title();supplement();refs()}
  else if mode in ("tables","figures"){
    capture({sections();s("tables");s("figures")},source-only:true)
    replay(if mode=="tables"{table}else{image})
    if mode=="figures"{field(l("Figure legends"),s("figure-legends"))}
  }
  else{
    if mode=="complete"{title-page();pagebreak(weak:true)}
    title()
    if mode=="main" and named and authors.len()>0{
      authors.map(a=>a.name).join([, ]);parbreak()
      l("blind");parbreak()
    }
    abstracts()
    capture({sections();s("tables");s("figures")})
    field(l("AI disclosure"),ai-value)
    field(l("Data availability"),s(if named{"data-availability"}else{"data-availability-blind"}))
    field(l("Declaration of competing interests"),conflict-value)
    if mode=="complete"{replay(table);replay(image)}
    else{field(l("Figure legends"),s("figure-legends"))}
    refs()
    if mode=="complete"{supplement()}
    else if ("appendix","supplementary").any(k=>has(s(k))){l("separate_supp");parbreak()}
    if mode=="main" and named and (authors.len()>0 or ("cover-letter","acknowledgements","funding","author-contributions","author-contacts").any(k=>has(s(k))) or has(fund)){l("cover");parbreak()}
    if mode=="complete" and named{field(l("Cover letter"),s("cover-letter"));field(l("Figure legends"),s("figure-legends"))}
  }
}
