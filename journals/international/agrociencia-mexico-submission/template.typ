#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let lang=m("lang",default:"es-MX").split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let mode=m("document_mode",default:"main")
  let article=m("article_type",default:"research")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(top:25mm,bottom:20mm,left:15mm,right:15mm),numbering:"1",number-align:bottom+right)
  set text(font:("Palatino Linotype",)+latin-serif,size:10pt,lang:lang,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:12pt)
  set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"page",number-margin:left,number-align:right,number-clearance:8pt)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):it=>upper(it.body)
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(weight:"bold")
  show heading.where(level:5):set text(weight:"bold")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.caption:set text(weight:"regular",size:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:12pt)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  let field(label,body)=if has(body){
    heading(level:1,numbering:none,label)
    body
    parbreak()
  }
  let title()=if has(m("title")){block(width:100%,sticky:true,align(center,text(size:12pt,weight:"bold",upper(m("title")))))}
  let authors()=if people.len()>0{
    block(width:100%,sticky:true,align(center,people.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}
      #if a.at("corresponding",default:false){super("*")}
    ]).join([, ])))
    for (i,u) in orgs.enumerate(){
      [#super(str(i+1)) #u]
      parbreak()
    }
    for a in people{
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){[#if a.at("corresponding",default:false){text(tr("* Autor de correspondencia: ","* Corresponding author: "))}#a.email];parbreak()}
    }
  }

  let letter()=if not blind{
    title()
    authors()
    field(tr([Carta de presentación],[Cover letter]),s("cover-letter"))
    field(tr([Datos y sugerencias de revisores],[Contact details and suggested reviewers]),s("author-contacts"))
  }
  if mode=="cover-letter"{letter()}else if mode=="title-page"{title();authors()}else{
    block(width:100%,align(right,if article=="review"{tr("Artículo de revisión","Review article")}else if article=="note"{tr("Nota científica","Scientific note")}else if article=="research"{tr("Artículo científico","Research article")}else{tr("Ensayo","Essay")}))
    title()
    authors()
  field(tr([Resumen],[Abstract]),s("abstract"))
  if has(m("keywords_list",default:())){block(width:100%)[#strong[#tr("Palabras clave","Keywords"):] #m("keywords_list",default:()).join(", ")]}
  if has(s("abstract-en")){field([Abstract],s("abstract-en"))}
  if has(m("keywords_en_list",default:())){block(width:100%)[#strong[Keywords:] #m("keywords_en_list",default:()).join(", ")]}
  s("body")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context [#tr("Anexo","Appendix") #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  s("tables")
  s("figures")
  if not blind{field(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"))}
  if has(s("bibliography")){
    heading(level:1,numbering:none)[#tr("REFERENCIAS","REFERENCES")]
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:12pt,hanging-indent:18pt)
  }

    if not blind and (has(s("cover-letter")) or has(s("author-contacts"))){
      if mode=="complete"{pagebreak(weak:true);letter()}
      else{block(width:100%)[#tr("La carta y los datos de contacto están en la exportación «Carta de presentación».","The cover letter and contact details are in the cover letter export.")]}
    }
  }
}
