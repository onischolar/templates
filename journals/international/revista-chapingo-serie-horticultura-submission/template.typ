#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let lang=meta.lang_code.split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let mode=m("document_mode",default:"main")
  let article=m("article_type",default:"research")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:12.7pt)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","complete"){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:5):set text(size:12pt,style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.caption:set text(weight:"regular",size:12pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>block(width:100%,sticky:true,{it;v(3pt)})
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:("Times New Roman",)+latin-serif,size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  let field(label,body)=if has(body){
    block(width:100%,sticky:true,above:8.7pt,below:4pt,strong(label))
    body
    parbreak()
  }
  let title()=if has(m("title")){block(width:100%,sticky:true,align(center,text(font:("Times New Roman",)+latin-serif,size:14pt,weight:"bold",m("title"))))}
  let authors()=if not blind{
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[
        #a.name #if has(a.at("orcid",default:"")){[(#a.orcid)]}#if orgs.len()>1 and units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}
        #if a.at("corresponding",default:false){super("*")}
      ]).join(linebreak()))
      for (i,u) in orgs.enumerate(){[#if orgs.len()>1{super(str(i+1))} #u];parbreak()}
      for a in people{
        if has(a.at("email",default:"")){[#if a.at("corresponding",default:false){text(tr("* Autor de correspondencia: ","* Corresponding author: "))}#a.email];parbreak()}
      }
    }
    if ("corresponding_author","corresponding_address","corresponding_email","corresponding_phone").any(k=>has(m(k))){
      block(width:100%,[#strong[#tr([Autor de correspondencia:],[Corresponding author:])] #m("corresponding_author") #m("corresponding_address") #m("corresponding_email") #m("corresponding_phone")])
    }
  }

  let letter()=if not blind{
    title()
    authors()
    field(tr([Carta de presentación],[Cover letter]),s("cover-letter"))
    field(tr([Datos y sugerencias de revisores],[Contact details and suggested reviewers]),s("author-contacts"))
  }
  if mode=="cover-letter"{letter()}else if mode=="title-page"{title();authors()}else{
    block(width:100%,align(right,if article=="review"{tr("Artículo de revisión","Review article")}else if article=="note"{tr("Nota científica","Scientific note")}else if article=="research"{tr("Artículo científico","Research article")}else{tr("Descripción de cultivar","Description of new cultivar")}))
    title()
    authors()
  field(tr([Resumen],[Abstract]),s("abstract"))
  if has(m("keywords_list",default:())){
    let keyline=m("keywords_list",default:()).join(", ")
    block(width:100%)[#strong[#tr("Palabras clave","Keywords"):] #keyline#if not keyline.ends-with("."){[.]}]
  }
  s("body")
  if has(s("conclusion")) or has(s("conclusions")){heading(tr([Conclusiones],[Conclusions]));s("conclusion");s("conclusions")}
  s("tables")
  s("figures")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#tr([Anexo],[Appendix]) #numbering("A",n.first())]}else{numbering("A.1",..n)}},supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if not blind{field(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"));field(tr([Financiamiento],[Funding]),s("funding"))}
  let coi=if blind{s("anonymous-conflict-of-interest")}else{s("conflict-of-interest")}
  heading(tr([Declaración de conflicto de intereses],[Declaration of conflict of interest]))
  if has(coi){coi}
  heading(tr([Declaración del uso de IA],[Declaration of the use of AI]))
  if has(s("ai-declaration")){s("ai-declaration")}
  if has(s("bibliography")){
    heading(level:1,numbering:none)[#tr("Referencias","References")]
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:12.7mm)
  }

    if not blind and (has(s("cover-letter")) or has(s("author-contacts"))){
      if mode=="complete"{pagebreak(weak:true);letter()}
      else{block(width:100%)[#tr("La carta y los datos de contacto están en la exportación «Carta de presentación».","The cover letter and contact details are in the cover letter export.")]}
    }
  }
}
