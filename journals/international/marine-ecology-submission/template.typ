#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let part=g("document_part",d:"main")
  let kind=g("article_type",d:"research")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let mails=authors.filter(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()>0{marked}else{mails.slice(0,calc.min(1,mails.len()))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  let section(l,v)=if has(v){heading(numbering:none,outlined:false,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    let labels=(research:[Research Article],review:[Review Article],concept:[Concept Analysis],perspective:[Perspective],thinking:[Thinking Beyond the Data],short:[Short Communication],book:[Book Review])
    block(labels.at(kind,default:[Research Paper]))
    if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("present_address",default:"")){footnote([#if has(a.at("note",default:"")){[#a.note; ]}Present address: #a.present_address])}else if has(a.at("note",default:"")){footnote(a.note)}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for contact in contacts{pair([Corresponding author],[#contact.name #contact.at("email",default:"")])}
      for a in authors{
        let details=(
          if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){[Address: #a.address]},
          if a not in contacts and has(a.at("email",default:"")){[Email: #a.email]},
          if has(a.at("orcid",default:"")){[ORCID: #a.orcid]},
        ).filter(has)
        if details.len()>0{block(width:100%,[#a.name: #details.join([; ])])}
      }
          }
  }
  let statements()={
    for (label,key,required) in (([Acknowledgments],"acknowledgements",false),([Funding],"funding",false),([Data availability],"data-availability",true),([Conflict of interest],"competing-interests",true),([Consent],"consent",false),([Registration],"trial-registration",false),([Permissions],"permissions",false),([Author contributions],"author-contributions",false)){
      let v=safe(key)
      if has(v){section(label,v)}else if required and has(s("body")){heading(numbering:none,outlined:false,label)}
    }
  }
  let abstract()={
    let fields=(("Background","abstract-background"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if has(s("abstract")) or fields.any(x=>has(s(x.at(1)))){
      heading(numbering:none,outlined:false)[Abstract]
      s("abstract")
      for (label,key) in fields{pair(label,s(key))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
    section([Practitioner Points],s("practitioner-points"))
  }
  let body()={
    let raw=s("body")
    let nodes=if has(raw){raw.at("children",default:(raw,))}else{()}
    let idx=nodes.position(n=>n.func()==heading and n.at("depth",default:1)==1 and lower(number-text(n.body)) in ("methods","materials and methods","materials & methods","methodology","methods and materials"))
    let ai=safe("ai-declaration")
    let ethics=safe("ethics-statement")
    if idx!=none and (has(ai) or has(ethics)){
      let next=nodes.slice(idx + 1).position(n=>n.func()==heading and n.at("depth",default:1)==1)
      let stop=if next==none{nodes.len()}else{idx + 1 + next}
      nodes.slice(0,stop).join()
      section([Ethics approval],ethics)
      section([AI use disclosure],ai)
      nodes.slice(stop).join()
    }else{raw;section([Ethics approval],ethics);section([AI use disclosure],ai)}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let nodes=a.at("children",default:(a,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:nodes.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(start,stop).join()
      }
    }
  }
  let capture-figure(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    else{(body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
    let alt=f.at("alt",default:none)
    if alt==none{alt=data.body.at("alt",default:none)}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,alt:alt,..data))<mareco-art>])
  }
  let capture-image(i)=pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[],alt:i.at("alt",default:none)))<mareco-art>])
  let source-art(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<mareco-art>])
    show image:capture-image
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<mareco-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:e=>context{
    if not query(<mareco-hidden-note>).any(m=>m.value==e.note.location()) and not query(<mareco-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let table-body(body)=context{
    let start=here()
    counter("mareco-local-note").update(0)
    {
      show footnote:f=>{
        counter("mareco-local-note").step()
        context{
          let n=counter("mareco-local-note").get().first()
          let mark=("†","‡","§","¶").at(calc.rem(n - 1,4)) * (calc.floor((n - 1)/4)+1)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<mareco-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<mareco-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions
      v(6pt,weak:true)
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let export-art(kind,legends:false)=context{
    let art=query(<mareco-art>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,p) in art.enumerate(){
      if not legends and i > 0{pagebreak(weak:true)}
      let cap=if p.n!=none or has(p.title){[#p.supplement #p.n. #p.title]}
      if not legends and kind==table and cap!=none{block(width:100%,sticky:true,cap)}
      if not legends{if kind==table{table-body(p.body)}else{align(center,p.body)}}
      if legends and cap!=none{block(width:100%,cap)}
      if legends or kind==table{
        if has(p.translated){block(p.translated)}
        if has(p.note){block(p.note)}
        p.footnotes
        if kind==image and has(p.alt) and (p.title==none or (p.title!=text(p.alt) and p.title.at("text",default:"")!=p.alt)){block([Alt text: #p.alt])}
      }
    }
  }
  let art-content()={s("body");s("tables");s("figures");appendix()}
  if part in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    source-art(art-content())
    export-art(if part=="tables"{table}else{image},legends:part=="captions")
    if part=="captions"{section([Additional figure captions],s("figure-legends"))}
    return
  }
  if part=="title-page"{title();statements();return}
  if part=="cover-letter"{title();if named{section([Cover letter],s("cover-letter"))};return}
  if part=="supplement"{
    title()
    if has(g("supplement_title")){heading(numbering:none,outlined:false,g("supplement_title"))}
    if has(g("supplement_description")){block(g("supplement_description"))}
    section([Supplementary material],s("supplementary"))
    refs()
    return
  }
  title()
  statements()
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  abstract()
  let revised(content)={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<mareco-hidden-note>]);[(#f.body)]}
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      capture-figure(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      block([#f.supplement#if n!=none{[ #n]} is supplied separately.])
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<mareco-art>
      #block[This table is supplied separately.]
    ])
    show image:i=>{capture-image(i);block[This image is supplied separately.]}
    content()
  }
  let main-body()={body();s("tables");s("figures")}
  if part=="revision-main"{revised(main-body)}
  else{
    show footnote:f=>if part=="main"{context{pdf.artifact([#metadata(f.location())<mareco-hidden-note>]);[(#f.body)]}}else{f}
    main-body()
  }
  section([Code availability],safe("code-availability"))
  refs()
  if part=="revision-main"{revised(appendix)}
  else{
    show footnote:f=>if part=="main"{context{pdf.artifact([#metadata(f.location())<mareco-hidden-note>]);[(#f.body)]}}else{f}
    appendix()
  }
  if part=="revision-main"{context{
    if query(<mareco-art>).any(m=>m.value.kind==table and m.value.n==none){block[Unnumbered tables are supplied separately.]}
    if query(<mareco-art>).any(m=>m.value.kind==image){
      heading(numbering:none,outlined:false)[Figure legends]
      export-art(image,legends:true)
    }
  }}
  section([Additional figure captions],s("figure-legends"))
  if part=="complete"{
    if has(s("supplementary")){
      pagebreak(weak:true)
      if has(g("supplement_title")){heading(numbering:none,outlined:false,g("supplement_title"))}
      if has(g("supplement_description")){block(g("supplement_description"))}
      section([Supplementary material],s("supplementary"))
    }
    if named and has(s("cover-letter")){pagebreak(weak:true);section([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
