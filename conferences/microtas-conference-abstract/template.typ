#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind {()} else {meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let font=("Times New Roman",)+latin-serif
  let refs=s("bibliography")
  let fig=s("figures")
  let tabs=s("tables")
  let body=s("body")
  let unit-name(a)=units(a).map(z=>z.name).join("; ")
  let names=authors.map(a=>a.name).join([, ])
  let unit-line=orgs.map(z=>z.name).join([; ])
  set page(paper:"a4",margin:(top:19mm,bottom:25.4mm,x:19mm),numbering:none)
  set text(font:font,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:8pt,justify:true)
  block(width:100%,above:0pt,below:10pt,align(center,text(weight:"bold",size:11pt,meta.title)))
  if authors.len()>0 {block(width:100%,below:3pt,align(center,names))}
  if has(unit-line){block(width:100%,below:8pt,align(center,unit-line))}
  if has(g("topic")){block(width:100%,below:7pt,[#strong[Topic:] #g("topic")])}
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  set figure(gap:4pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt,style:"italic")
  show table:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  let record-art(f)=context {
    let a=oni-parts(f)
    pdf.artifact([#metadata(if a==none {(raw:true,body:f)} else {(raw:false,parts:a)})<conference-artwork>])
  }
  let record-table(t)=pdf.artifact([#metadata((raw:true,body:t))<conference-artwork>])
  let keep-one(f)=context {
    if counter(figure.where(kind:image)).at(f.location()).first()==1 {f}
    else{record-art(f)}
  }
  {
    show figure.where(kind:image):keep-one
    show figure.where(kind:table):record-art
    show table:record-table
    if has(s("abstract")){s("abstract");parbreak()}
    body
  }
  if not meta.is_blind and has(s("acknowledgements")){block(above:5pt,s("acknowledgements"))}
  if has(g("word-count")){block(above:8pt,[Word Count: #g("word-count")])}
  let references()=if has(refs){
    block(sticky:true,above:7pt,below:5pt,text(size:12pt,weight:"bold",[REFERENCES]))
    render-bib(refs,size:11pt,leading:3pt,entry-spacing:4pt,hanging-indent:12pt)
  }
  if g("references-page",d:"figures")=="text"{references()}
  context {
    let artwork=query(<conference-artwork>).map(x=>x.value)
    if artwork.len()>0 or has(fig) or has(tabs) or (has(refs) and g("references-page",d:"figures")!="text") {
      pagebreak(weak:true)
      for a in artwork {if a.raw{a.body}else{oni-figure-layout(a.parts)}}
      if has(fig){fig}
      if has(tabs){tabs}
      if g("references-page",d:"figures")!="text"{references()}
    }
  }
  if has(s("appendix")) {
    context {
      let old-f=counter(figure.where(kind:image)).get()
      let old-t=counter(figure.where(kind:table)).get()
      let old-e=counter(math.equation).get()
      let ap=s("appendix")
      let pieces=ap.fields().at("children",default:(ap,))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())) {
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{numbering("A.1",i+1,..ns.pos().slice(1))})
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:8pt,below:4pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
          show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
        }
      }
      counter(figure.where(kind:image)).update(old-f)
      counter(figure.where(kind:table)).update(old-t)
      counter(math.equation).update(old-e)
    }
  }
}

