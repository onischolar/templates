#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],(),"")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:158mm,height:228mm,margin:20mm)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:5mm,all:true),leading:1.65pt,spacing:1.65pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:1.65pt,justify:false)
  show heading:set block(width:100%,above:12.65pt,below:6pt,sticky:true)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:1.35pt,spacing:1.35pt,first-line-indent:0pt,justify:true)
  set table(align:left+top,inset:(x:2.8pt,y:2.8pt),stroke:(x,y)=>(top:.5pt,bottom:.5pt,left:if x>0{.5pt}))
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:true)
  let affiliation(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup().join("; ")
  if named{
    for a in authors{
      block(width:100%,below:10pt,align(center,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
        a.name
        if has(a.at("email",default:"")){linebreak();a.email}
        if has(a.at("orcid",default:"")){linebreak();[ORCID ID: #a.orcid]}
        if has(affiliation(a)){linebreak();affiliation(a)}
      }))
    }
  }
  if has(meta.title){block(width:100%,above:10pt,below:18pt,sticky:true,align(center,text(font:("Cambria",)+latin-serif,size:11pt,weight:"bold",meta.title)))}
  {
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:6pt,justify:true)
    if has(g("jel_codes")){block([*JEL Classification:* #emph(g("jel_codes"))])}
    if meta.keywords_list.len()>0{block([*Keywords:* #emph(meta.keywords_list.join("; "))])}
    if has(s("abstract")) or ("abstract-background","abstract-objective","abstract-methods","abstract-results").any(k=>has(s(k))){
      block(width:100%,above:6pt,below:6pt,sticky:true,align(center,strong[Abstract]))
      if has(s("abstract")){s("abstract")}
      for (label,k) in (("Research background:","abstract-background"),("Purpose of the article:","abstract-objective"),("Methods:","abstract-methods"),("Findings & value added:","abstract-results")){
        if has(s(k)){block([#strong(label) #s(k)])}
      }
    }
  }
  let dest(kind,n)=label("oc-annex-"+kind+"-"+str(n))
  let num(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<oc-collected>).any(x=>x.value.at("origin",default:none)==f.location()){
      let word=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(if f.kind==table{"table"}else{"image"},num(f)),[#if word!=none{[#word ]}#numbering(f.numbering,num(f))])
    }else{r}
  }
  let collect(f)=context{
    let q=oni-parts(f)
    if q==none{return f}
    let k=if f.kind==table{"table"}else{"image"}
    pdf.artifact([#metadata((kind:k,origin:f.location(),n:num(f),body:q.body,title:q.title,translated:q.translated,note:q.note,footnotes:q.footnotes))<oc-collected>])
  }
  let capture(c)={
    show figure.where(kind:image):collect
    show figure.where(kind:table):collect
    // An uncaptained table in an ordinary body is annex material too.
    show table:t=>pdf.artifact([#metadata((kind:"bare-table",origin:none,n:0,body:t,title:none,translated:none,note:none,footnotes:none))<oc-collected>])
    c
  }
  capture(s("body"))
  capture(s("figures"))
  capture(s("tables"))
  if has(s("bibliography")){
    block(width:100%,above:10pt,below:6pt,sticky:true,text(font:("Cambria",)+latin-serif,size:10pt,weight:"bold")[References])
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:5mm)
  }
  let named-or-safe(k,safe)=if named{s(k)}else{s(safe)}
  let declaration(label,value,font:latin-serif)={
    if has(value){
      block(width:100%,above:8pt,below:3pt,sticky:true,text(font:font,size:9pt,weight:"bold",label))
      block({set text(font:font,size:9pt);set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt,justify:true);value})
    }
  }
  if named{declaration("Acknowledgments",s("acknowledgements"));declaration("Funding information",s("funding"))}
  declaration("AI declaration statement",named-or-safe("ai-declaration","ai-declaration-blind"),font:("Arial",)+latin-sans)
  declaration("Compliance with ethical standards",named-or-safe("ethics","ethics-blind"))
  declaration("Data availability statement",named-or-safe("data-availability","data-availability-blind"))
  if named{declaration("Author contributions",s("author-contributions"))}
  declaration("Conflict of interest statement",named-or-safe("conflicts","conflicts-blind"))
  if named{declaration("Publisher’s note",s("publisher-note"))}
  context {
    let items=query(<oc-collected>).map(x=>x.value)
    if items.len()>0 or has(s("appendix")){
      heading(numbering:none)[Annex]
      // Author's annex text belongs here; collect its display items before the final list.
      capture(s("appendix"))
    }
  }
  context {
    let items=query(<oc-collected>).map(x=>x.value)
    for q in items{
      if q.kind!="bare-table"{[#metadata(none)#dest(q.kind,q.n)]}
      if q.title!=none{
        let word=if q.kind=="table"{[Table]}else{[Figure]}
        block(width:100%,above:10pt,below:5pt,sticky:true,text(size:10pt,[#strong([#word #q.n.]) #q.title]))
      }
      if q.translated!=none{block(width:100%,below:5pt,sticky:true,text(size:10pt,q.translated))}
      q.body
      if q.note!=none{block(width:100%,above:4pt,text(size:9pt,q.note))}
      if q.footnotes!=none{q.footnotes}
    }
  }
}
