#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let m(k, default: "") = {
    let value = meta.at(k, default: default)
    if value == none { default } else { value }
  }
  let s(k) = slots.at(k, default: none)
  let es = m("lang_code", default: "es") == "es"
  let loc(sp, en) = if es { sp } else { en }
  let title-page = m("file_type", default: "manuscript") == "title-page"
  let blind = m("is_blind", default: false)
  let people = if not blind { m("authors", default: ()) } else { () }
  let title = m("title")
  let title-es = if es { title } else { m("title_es") }
  let title-en = if es { m("title_en") } else { title }
  let abstract-es = if es and has(s("abstract")) {s("abstract")} else {s("abstract-es")}
  let abstract-en = if not es and has(s("abstract")) {s("abstract")} else {s("abstract-en")}
  let keywords-es = if es { m("keywords_list", default: ()).join("; ") } else { m("keywords_es") }
  let keywords-en = if es { m("keywords_en_list", default: ()).join("; ") } else { m("keywords_list", default: ()).join("; ") }
  let internal-notice = loc("Este archivo es de uso interno y no debe compartirse con los evaluadores.", "This file is for internal use only and must not be shared with reviewers.")
  set document(title:title, author:people.map(a=>a.at("name",default:"")))
  set page(paper:"us-letter",
    margin:(left:if title-page {1in}else{1.25in}, right:if title-page {1in}else{1.25in},top:1in,bottom:1in),
    header:if title-page {align(left,text(font:latin-serif,size:10pt,style:"italic",internal-notice))} else {none},
    footer:if title-page {none}else{context align(right,counter(page).display("1"))})
  set text(font:latin-serif,size:11pt,lang:if es {"es"}else{"en"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.65pt,spacing:8pt,justify:false)
  let field(label,value,always:false) = {
    if has(value) or always {
      block(width:100%,sticky:true,below:2pt,strong(label))
      if has(value) { block(width:100%,below:8pt,value) }
    }
  }
  let disclosure(label,value,optional:false) = {
    if has(value) or not optional {
      heading(numbering:none,level:1,label)
      if has(value) {value}
    }
  }
  set heading(numbering:"1.1.1")
  show heading:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:set text(weight:"bold",size:11pt)
  show heading.where(level:1):set block(above:18pt,below:8pt)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  if title-page {
    align(center, block(width:100%,below:18pt, text(size:14pt,weight:"bold",loc("Página de título — Revista de Análisis Económico – Economic Analysis Review","Title Page — Revista de Análisis Económico – Economic Analysis Review"))))
    field("Title of the article, in English (max. 15 words):",title-en,always:true)
    field("Título del artículo, en español (máx. 15 palabras):",title-es,always:true)
    field(loc("Título abreviado (máx. 60 caracteres):","Running head (max. 60 characters):"),m("running_head"),always:true)
    if not blind {
    heading(numbering:none,loc("Datos de los autores","Author Details"))
    {
      set table(stroke:.5pt,inset:(x:3pt,top:3pt,bottom:5pt),align:left+top)
      show table.cell:set par(leading:1.65pt,spacing:2pt)
      table(columns:(20pt,1fr,1.43fr,1.2fr,1.1fr),
        table.header(..(loc("N.º","#"),loc("Nombre completo","Full name"),loc("Afiliación y ROR","Affiliation and ROR"),loc("Correo electrónico","E-mail"),"ORCID").map(strong)),
        ..people.enumerate().map(((i,a))=>{
          let orgs=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
          if orgs.len()==0 and has(a.at("affiliation",default:"")) {orgs=(a.affiliation,)}
          (str(i+1),a.at("name",default:""),orgs.join([; ]),a.at("email",default:""),a.at("orcid",default:""))
        }).flatten()
      )
    }
    let correspondents=people.filter(a=>a.at("corresponding",default:false))
    field(loc("Autor de correspondencia:","Corresponding author:"),correspondents.map(a=>[ #a.at("name",default:"") #if has(a.at("email",default:"")) [— #a.email] ]).join([; ]),always:true)
    disclosure(loc("Agradecimientos","Acknowledgments"),s("acknowledgements"))
    disclosure(loc("Financiamiento","Funding"),m("funding"))
    disclosure(loc("Conflictos de interés","Conflicts of Interest"),m("conflicts"))
    disclosure(loc("Disponibilidad de datos y código","Data and Code Availability"),m("data_code"))
    disclosure(loc("Aprobación ética","Ethics Approval"),m("ethics"))
    disclosure(loc("Contribución de los autores (CRediT)","Author Contributions (CRediT)"),s("author-contributions"))
    disclosure(loc("Uso de inteligencia artificial","Use of Artificial Intelligence"),m("ai_use"))
    disclosure(loc("Versiones previas y preprints","Prior Versions and Preprints"),m("prior_versions"))
    disclosure(loc("Notas biográficas breves (opcional)","Brief Biographical Notes (optional)"),s("biography"),optional:true)
    heading(numbering:none,loc("Confirmación de autoría","Authorship Confirmation"))
    loc("Al enviar este archivo, el autor de correspondencia confirma, en nombre de todos los coautores, que el trabajo es inédito y no está en evaluación en otra revista; que todos los autores leyeron y aprobaron esta versión; y que los autores asumen plena responsabilidad por su contenido, incluida la verificación de cada referencia.","By submitting this file, the corresponding author confirms, on behalf of all co-authors, that the work is original and is not under consideration by another journal; that every author listed has read and approved this version; and that the authors take full responsibility for its content, including the verification of every reference.")
    }
  } else {
    align(center,block(width:100%,below:18pt,text(size:13pt,weight:"bold",if blind {loc("Manuscrito anónimo — Revista de Análisis Económico","Anonymous Manuscript — Revista de Análisis Económico")} else {loc("Manuscrito — Revista de Análisis Económico","Manuscript — Revista de Análisis Económico")})))
    field(loc("Título del artículo","Title of the article"),(title-es,title-en).filter(has).join([ · ]))
    if not blind and people.len() > 0 {
      align(center,people.map(a=>{
        let orgs=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if orgs.len()==0 and has(a.at("affiliation",default:"")) {orgs=(a.affiliation,)}
        (a.at("name",default:""),orgs.join([; ])).filter(has).join([ · ])
      }).join(linebreak()))
      parbreak()
    }
    if has(abstract-es) or has(abstract-en) {
      block(width:100%,sticky:true,strong(loc("Resumen / Abstract","Abstract / Resumen")))
      if has(abstract-es) {text(lang:"es",abstract-es);parbreak()}
      if has(abstract-en) {text(lang:"en",abstract-en);parbreak()}
    }
    field(loc("Palabras clave / Keywords y códigos JEL","Keywords / Palabras clave and JEL codes"),(keywords-es,keywords-en,if has(m("jel_codes")){[JEL: #m("jel_codes")]}else{none}).filter(has).join([ · ]))
    set figure(numbering:"1")
    set math.equation(numbering:"(1)")
    show figure.where(kind:image):set figure(supplement:loc("Figura","Figure"))
    show figure.where(kind:table):set figure(supplement:loc("Tabla","Table"),gap:6pt)
    set figure.caption(separator:linebreak())
    show figure.caption:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
    show figure.caption:c=>context {
      if c.numbering!=none {strong[#c.supplement #c.counter.display(c.numbering)];linebreak()}
      emph(c.body)
    }
    show figure:set block(above:8pt,below:8pt)
    show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
    show: oni-figures.with(layout:p=>{
      p.words
      if p.kind==table {
        block(width:100%,sticky:true,below:6pt,align(left,p.captions))
        align(left,p.body)
      } else {
        align(center,p.body)
        block(width:100%,above:5pt,align(left,p.captions))
      }
      if p.note!=none {block(width:100%,above:3pt,align(left,p.note))}
      p.footnotes
    })
    if has(s("body")) {s("body")}
    if not blind and has(s("acknowledgements")) {
      disclosure(loc("Agradecimientos","Acknowledgments"),s("acknowledgements"))
    }
    if has(s("bibliography")) {
      heading(numbering:none,loc("Referencias","References"))
      render-bib(s("bibliography"),size:11pt,leading:1.65pt,hanging-indent:36pt,entry-spacing:8pt)
    }
    if has(s("appendix")) {
      heading(numbering:none,loc("Anexo","Appendix"))
      s("appendix")
    }
  }
  if not title-page and has(s("abstract")) and has(s(if es{"abstract-es"}else{"abstract-en"})) and s("abstract")!=s(if es{"abstract-es"}else{"abstract-en"}) {
    block(width:100%,text(style:"italic",if es{"Se han completado dos resúmenes en español. Se utiliza el resumen principal; vacíe ese campo para usar el otro."}else{"Two English abstract fields contain text. The main abstract is used; clear it to use the other version."}))
  }
}
