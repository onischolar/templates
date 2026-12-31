#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("statement-of-ethics","conflict-of-interest","funding","data-availability","ai-declaration"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(x:25mm,top:25mm,bottom:20mm),numbering:"1",number-align:right)
  set text(font:("Calibri","Carlito")+latin-sans,size:11pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  let body-leading=1.5 * 1.15 * 11pt - 11pt
  set par(leading:body-leading,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:("Cambria",)+latin-serif,size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,if c.kind==image{[Fig. #c.counter.display(c.numbering). #c.body]}else{c})
  set table(align:left+top,stroke:(x:none,y:.5pt),inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let titlefont=("Cambria",)+latin-serif
  let head(t,large:false)=heading(numbering:none,outlined:false,text(font:titlefont,size:if large{13pt}else{12pt},weight:"bold",t))
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(body,title)=block(width:100%,above:4pt,[*Alt text:* #let v=image-alt-values(body).filter(x=>x not in ("",none) and x!=alt-plain(title)).dedup();#if v.len()>0{v.join("; ")}else{[Please add alternative text describing this figure.]}])
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let title()={
    align(center,text(font:titlefont,size:14pt,style:"italic",weight:"bold",g("article_type",d:"Research Article")))
    align(center,text(font:titlefont,size:14pt,style:"italic",weight:"bold",meta.title))
  }
  let identities()=if a.len()>0{
    align(center,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in equal{if x==equal.first() and equal.len()>1{footnote(numbering:_=>[†],[#equal.map(x=>x.name).join(", ") contributed equally.])}else{super("†")}}]).join(", "))
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u.name])}
    for x in a{
      if has(x.at("present_address",default:"")){block(width:100%,[#x.name — Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[#x.name — ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,[#x.name #footnote(x.note)])}
    }
    for x in a.filter(x=>x.at("corresponding",default:false)){
      block(width:100%,[Corresponding Author: #x.name#if has(x.at("address",default:"")){[; #x.address]}#if has(x.at("email",default:"")){[; E-mail address: #x.email]}])
    }
    for x in a.filter(x=>not x.at("corresponding",default:false) and has(x.at("email",default:""))){block(width:100%,[#x.name — #x.email])}
    if has(s("contact-details")){s("contact-details")}
  }
  let abstracts()={
    let fields=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
      head([Abstract],large:true)
      if has(s("abstract")){s("abstract")}
      for (k,l) in fields{if has(s(k)){block(width:100%,[#strong(l): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    sec("lay-summary",[Lay summary])
  }
  let declarations()={
    head([Statements],large:true)
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("ai-declaration")){
      head([Acknowledgements])
      if not meta.is_blind{s("acknowledgements")}
      if has(s("ai-declaration")){block(width:100%,s("ai-declaration"))}
    }
    sec("statement-of-ethics",[Statement of Ethics],required:true)
    sec("conflict-of-interest",[Conflict of Interest Statement],required:true)
    sec("funding",[Funding Sources],required:true)
    if not meta.is_blind{sec("author-contributions",[Author Contributions],required:true)}
    sec("data-availability",[Data Availability Statement],required:true)
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){head([References],large:true);if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:body-leading,entry-spacing:6pt,hanging-indent:14pt)}else{s("bib_manual")}}
  }
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    content
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p);alt-line(p.body,p.title)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Fig.]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0 and kind==image{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if kind==image{alt-line(x.body,x.title)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"initial")
  if part=="cover"{title();if not meta.is_blind{identities();s("cover-letter");sec("ai-declaration",[Use of artificial intelligence])};return}
  if part=="graphical-abstract"{
    set page(width:143mm,height:auto,margin:8mm,numbering:none)
    show figure:f=>f.body
    s("graphical-abstract")
    return
  }
  if part in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    show footnote.entry: none
    source-art({s("body");s("figures");s("tables");render-appendix()})
    if part=="captions"{sec("figure-legends",[Figure Legends])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="supplement"{
    title();head([Supplementary material],large:true);s("supplementary");refs();return
  }
  title();identities()
  if has(g("short_title")){block(width:100%,[Short Title: #g("short_title")])}
  abstracts()
  {
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      if f.kind==image and part!="revised"{f}else{
        let p=oni-parts(f)
        if p!=none{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        }
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    s("body");s("figures");s("tables");render-appendix()
  }
  declarations();refs()
  sec("figure-legends",[Figure Legends])
  if part=="revised"{separate-art(image,legends:true)}
  context if query(<export-art>).any(m=>m.value.kind==table){head([Tables],large:true);separate-art(table)}
  if part=="complete"{
    sec("supplementary",[Supplementary material])
    if has(s("graphical-abstract")){head([Graphical abstract]);{show figure.caption:none;s("graphical-abstract")}}
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")){block(width:100%)[Supplementary material is supplied separately.]}
    if has(s("graphical-abstract")){block(width:100%)[Graphical abstract is supplied separately.]}
  }
}
