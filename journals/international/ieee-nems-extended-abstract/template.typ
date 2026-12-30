#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:20mm,y:25mm))
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,first-line-indent:0pt,leading:1.55pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,leading:1.55pt,spacing:2pt)
  set table(inset:2pt)
  show table:set par(first-line-indent:0pt,leading:1.55pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:2pt)
  let target(kind,n)=label("nems-art-"+(if kind==table{"table"}else{"image"})+"-"+str(n))
  let collect(f)=context {
    let p=oni-parts(f)
    let item=(kind:f.kind,origin:f.location(),n:counter(figure.where(kind:f.kind)).at(f.location()).first(),body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes})
    [#metadata(item)<nems-deferred>]
    pdf.artifact([]);block(width:100%,[ #f.supplement #item.n — see the artwork page.])
  }
  let bare(t)={
    [#metadata((kind:table,origin:none,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<nems-deferred>]
    pdf.artifact(block(width:100%,[Uncaptioned table — see the artwork page.]))
  }
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<nems-deferred>).any(x=>x.value.origin==f.location()){
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let prefix=if r.supplement==auto{f.supplement}else{r.supplement}
      link(target(f.kind,n),[#if prefix!=none{[#prefix ]}#numbering(f.numbering,n)])
    }else{r}
  }
  let section(label,v,bold:false)=if has(v){
    if bold{heading(strong(underline(label)));strong(v)}else{heading(underline(label));v}
    parbreak()
  }
  let artwork-source()={
    let novelty=(s("novelty"),s("abstract")).filter(has).join(parbreak())
    section([Novelty / Progress Claim(s)],novelty,bold:true)
    section([Background / State of the Art],s("background"))
    section([Description of the New Method or System],s("methods"))
    let results=(s("results"),s("body")).filter(has).join(parbreak())
    section([Experimental Results],results)
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")]}
    if has(s("appendix")){heading[Appendix];s("appendix")}
    s("figures");s("tables")
  }
  align(center,block(above:0pt,below:12pt,text(size:14pt,weight:"bold",meta.title)))
  if authors.len()>0{
    align(center,block(below:10pt,text(size:11pt,authors.map(a=>{
      let marks=units(a).map(u=>str(orgs.position(v=>v==u)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", "))))
  }
  let ack=s(if blind{"anonymous-acknowledgements"}else{"acknowledgements"})
  if authors.len()>0 or has(ack){
    place(bottom,scope:"parent",float:true,block(width:100%,stroke:.5pt,inset:7pt,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:1.15pt,spacing:1.15pt)
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];linebreak()}
      for a in authors{
        let vals=(a.at("location",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("note",default:"")).filter(has)
        if vals.len()>0{[#if a.at("corresponding",default:false){[Correspondence: ]}#a.name, #vals.join("; ")];linebreak()}
      }
      if not blind{s("title-note");s("author-note")}
      if has(ack){ack}
    }))
  }
  {
    show figure.where(kind:image).or(figure.where(kind:table)):collect
    show table:bare
    artwork-source()
  }
  context {
    let items=query(<nems-deferred>).map(x=>x.value)
    if items.len()>0 or has(s("bibliography")) or has(s("bib_manual")) or has(s("figure-legends")){
      pagebreak(weak:true)
      if items.len()>0{
        columns(2,gutter:20pt,{
          for item in items{
            if item.n!=none{[#metadata(none)#target(item.kind,item.n)]}
            if item.kind==table and item.title!=none{block(sticky:true,text(style:"italic",[Table #item.n. #item.title]))}
            item.body
            if item.kind==image and item.title!=none{block(text(style:"italic",[Figure #item.n: #item.title]))}
            if has(item.translated){item.translated}
            if has(item.note){item.note}
            item.footnotes
            parbreak()
          }
        })
      }
      s("figure-legends")
      if has(s("bibliography")) or has(s("bib_manual")){
        heading(strong[References])
        if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.55pt,entry-spacing:0pt)}else{s("bib_manual")}
      }
    }
  }
}
