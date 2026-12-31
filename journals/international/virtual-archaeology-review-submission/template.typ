#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let es=meta.lang_code=="es"
  let l(en,sp)=if es{sp}else{en}
  let part=g("document_part",d:"manuscript")
  let named=not meta.is_blind and part in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,left:20mm,right:20mm),numbering:"1",number-align:bottom+right,
    header:context{if counter(page).get().first()>1{align(center,text(size:8pt,meta.title))}},
    footer:context{grid(columns:(1fr,auto),align:(left,right),text(size:8pt,style:"italic","Virtual Archaeology Review"),text(size:8pt,counter(page).display("1")))})
  set text(font:("Arial",)+latin-sans,size:9pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  let lead=1.35pt
  set par(justify:true,leading:lead,spacing:6pt,first-line-indent:0pt)
  set columns(gutter:10mm)
  set heading(numbering:"1.1")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:3):set text(size:9pt)
  show heading.where(level:4):set text(size:9pt,weight:"regular")
  show heading.where(level:5):set text(size:9pt,weight:"regular")
  show heading:set par(justify:false,first-line-indent:0pt)
  set figure(gap:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:l("Table","Tabla"))
  show figure.where(kind:image):set figure(supplement:l("Figure","Figura"))
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(justify:false,leading:1.2pt,spacing:3pt,first-line-indent:0pt)
  show image.where(alt:none):set image(alt:l("Description not supplied.","Descripción no facilitada."))
  set table(stroke:(x,y)=>(left:if x>0{.5pt}else{none},bottom:if y==0{.5pt}else{none}),inset:3pt,align:center)
  show table:set text(size:8pt)
  show table.cell.where(y:0):set text(style:"italic",weight:"regular")
  show table.cell:set par(justify:false,leading:1.2pt,spacing:3pt)
  show footnote.entry:set text(size:8pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.2pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let raw-title(t,main:true)=if has(t){
    set par(justify:false,first-line-indent:0pt)
    set text(hyphenate:false)
    block(width:100%,above:if main{12pt}else{0pt},below:6pt,align(if main{center}else{left},text(size:if main{14pt}else{9pt},weight:"bold",style:if main{"normal"}else{"italic"},upper(t))))
  }
  let titles()={
    raw-title(meta.title)
    raw-title(if es{g("title_en")}else{g("title_es")},main:false)
    let same=if es{g("title_es")}else{g("title_en")}
    if has(same) and same!=meta.title{raw-title(same,main:false)}
  }
  let identity()=if named{
    set par(justify:false,leading:1.2pt,spacing:3pt)
    let aff(a)=a.affiliation_list.map(v=>v.name).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    if people.len()>0{
      block(width:100%,above:6pt,below:6pt,align(center,text(size:11pt,people.map(a=>[#a.name#super(aff(a).map(v=>numbering("a",units.position(t=>t==v)+1)).join(","))#if a.at("corresponding",default:false){super("*")}]).join([, ]))))
      for (i,u) in units.enumerate(){
        let persons=people.filter(a=>aff(a).contains(u))
        let detail=persons.map(a=>("department","address","location","email","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)).flatten().dedup()
        block(width:100%,above:3pt,align(center,text(size:8pt,[#super(numbering("a",i+1)) #u#if detail.len()>0{[, #detail.join("; ")]}])))
      }
      for a in people.filter(a=>aff(a).len()==0){
        block(width:100%,align(center,text(size:8pt,("address","location","email","orcid","present_address").map(k=>a.at(k,default:"")).filter(has).join("; "))))
      }
      let corr=people.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
      if corr==none{corr=people.find(a=>has(a.at("email",default:"")))}
      if corr!=none{block(width:100%,align(left,text(size:8pt,[#text("*") #l("Corresponding author","Autor de correspondencia"): #corr.name, #corr.email])))}
    }
    if present("contact-details"){s("contact-details")}
  }
  let field(t,body,required:false)=if required or has(body){block(width:100%,above:6pt,below:3pt,sticky:true,align(left,strong(t)));if has(body){body;parbreak()}}
  let combine(a,b)=if has(a) and has(b){[ #a #parbreak() #b ]}else if has(a){a}else{b}
  let keywordtext(k,fallback:false)={
    let extra=if has(g(k)){g(k).split(";").map(str.trim).filter(has)}else{()}
    let values=((if fallback{meta.keywords_list}else{()})+extra).dedup()
    if values.len()>0{values.join("; ")}
  }
  let front()={
    grid(columns:(22.7mm,1fr),gutter:8pt,align:(left+top,right+top),
      pdf.artifact(image("var-logo.png",width:22.7mm,alt:"Virtual Archaeology Review journal mark")),
      text(size:8pt,style:"italic","Virtual Archaeology Review"))
    titles();identity()
    field(l("Highlights:","Destacados:"),s("highlights"),required:true)
    if es{
      field("Resumen:",combine(s("abstract"),s("abstract-es")),required:true)
      field("Palabras clave:",keywordtext("keywords_es",fallback:true))
      field("Extended abstract:",combine(s("abstract-en"),s("extended-abstract")),required:true)
      field("Keywords:",keywordtext("keywords_en"))
    }else{
      field("Abstract:",combine(s("abstract"),s("abstract-en")),required:true)
      field("Keywords:",keywordtext("keywords_en",fallback:true))
      if present("abstract-es"){field("Resumen:",s("abstract-es"))}
      if has(g("keywords_es")){field("Palabras clave:",keywordtext("keywords_es"))}
      if present("extended-abstract"){field("Extended abstract:",s("extended-abstract"))}
    }
    line(length:100%,stroke:.6pt)
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let appendix()=if present("appendix"){context{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l("Appendix","Apéndice"))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(l("Appendix","Apéndice"))}
    c
  }}
  let details()={
    if named and (present("acknowledgements") or present("funding")){
      heading(numbering:none,l("Acknowledgements","Agradecimientos"));s("acknowledgements");s("funding")
    }
    if present("supplementary-note") or present("supplement") or present("supplementary"){
      heading(numbering:none,l("Supplementary files","Archivos suplementarios"))
      if present("supplementary-note"){s("supplementary-note")}else{block(l("Supplementary files are supplied separately.","Los archivos suplementarios se entregan por separado."))}
    }
    section(l("Author Contributions","Contribuciones de los autores"),if named{"author-contributions"}else{"author-contributions-blind"})
    heading(numbering:none,l("Statement on the Use of Artificial Intelligence","Declaración sobre el uso de inteligencia artificial"))
    s(if named{"ai-use"}else{"ai-use-blind"})
    section(l("Data availability","Disponibilidad de datos"),if named{"data-availability"}else{"data-availability-blind"})
    section(l("Competing interests","Conflictos de intereses"),if named{"conflicts"}else{"conflicts-blind"})
  }
  let body()={s("body");s("figures");s("tables");appendix();section(l("Additional notes","Notas adicionales"),"notes");section(l("Additional figure captions","Pies de figura adicionales"),"figure-legends");section(l("Additional table notes","Notas de tabla adicionales"),"table-legends");details()}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,l("References","Referencias"))
    if present("bibliography"){render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:6pt,hanging-indent:5mm)}else{s("bib_manual")}
  }
  let cover()={
    heading(numbering:none,l("Cover letter","Carta de presentación"))
    titles();identity()
    if has(g("submission_number")){block([#l("Submission number","Número de envío"): #g("submission_number")])}
    if has(g("word_count")){block([#l("Word count","Número de palabras"): #g("word_count")])}
    if has(g("abstract_word_count")){block([#l("Abstract word count","Palabras del resumen"): #g("abstract_word_count")])}
    if named and has(g("research_status")){block([#l("Research status","Situación investigadora"): #g("research_status")])}
    if named{section(l("Funding","Financiación"),"funding")}
    s(if named{"cover-letter"}else{"cover-letter-blind"})
  }
  if part=="cover"{cover();return}
  if part=="supplement"{heading(numbering:none,l("Supplementary files","Archivos suplementarios"));s("supplement");s("supplementary");return}
  if part=="title"{front();return}
  let is-body=("body","figures","tables","appendix").any(present)
  if not is-body{front();refs();return}
  context{
    if (es and (present("extended-abstract") or present("abstract-en"))) or oni-exceeds-page(front(),columns:1,share:.75){
      front()
      {set page(columns:2);body()}
    }else{
      set page(columns:2)
      place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,front()))
      body()
    }
  }
  refs()
  if part=="complete"{
    if present("supplement") or present("supplementary"){pagebreak(weak:true);heading(numbering:none,l("Supplementary files","Archivos suplementarios"));s("supplement");s("supplementary")}
    if present("cover-letter") or present("cover-letter-blind"){pagebreak(weak:true);cover()}
  }else if present("cover-letter") or present("cover-letter-blind"){block(l("Cover letter is supplied separately.","La carta de presentación se entrega por separado."))}
}
