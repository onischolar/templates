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
  let kind=g("article_type",d:"letter")
  let cover-available=has(safe("cover-letter"))
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let mails=authors.filter(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()>0{marked}else{mails.slice(0,calc.min(1,mails.len()))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let manuscript=part in ("main","complete")
  set page(width:210mm,height:276mm,columns:if manuscript{2}else{1},margin:(inside:17mm,outside:15mm,top:52pt,bottom:42pt),numbering:"1",number-align:top+right)
  set columns(gutter:6mm)
  set text(font:latin-serif.slice(4),size:9pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.71pt,spacing:3pt,justify:true,first-line-indent:(amount:8pt,all:false))
  set heading(numbering:none)
  show heading:set text(size:11.5pt,weight:"bold")
  show heading:set align(center)
  show heading.where(level:2):set text(size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(size:9.75pt,weight:"bold",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:9pt,style:"italic")
  show heading:set block(above:12pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set text(size:8pt)
  show table:set text(size:8.5pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  let section(l,v,required:false)=if has(v) or required{heading(numbering:none,outlined:false,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let note-authors=authors.filter(a=>has(a.at("present_address",default:"")) or has(a.at("note",default:"")))
  let title-notes()=for (i,a) in note-authors.enumerate(){
    footnote(numbering:n=>"")[#super("†"+str(i+1)) #a.name: #if has(a.at("note",default:"")){a.note} #if has(a.at("present_address",default:"")){[Present address: #a.present_address]}]
  }
  let title()={
    set par(first-line-indent:0pt,justify:false)
    let labels=(letter:[Letter],comment:[Comment],reply:[Reply])
    block(text(size:8pt,labels.at(kind,default:[Letter])))
    if has(meta.title){block(width:100%,sticky:true,below:14pt,align(center,text(size:21pt,weight:"bold",meta.title)))}
    if named and authors.len()>0{
      block(width:100%,align(center,text(size:11pt,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if a in note-authors{super("†"+str(note-authors.position(x=>x==a)+1))}
       ]).join(", "))))
      set text(size:8pt)
      for (i,u) in orgs.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for contact in contacts{pair([Corresponding author],[#contact.name #contact.at("email",default:"")])}
      for a in authors{
        let details=(
          if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){[Address: #a.address]},
          if a not in contacts and has(a.at("email",default:"")){[Email: #a.email]},
          if has(a.at("orcid",default:"")){[ORCID: #a.orcid]},
        ).filter(has)
        if details.len()>0{block(width:100%,[#a.name: #details.join([; ])])}
      }
      if has(g("correspondence_address")){block([*Correspondence address:* #g("correspondence_address")])}
      s("author-note")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2.71pt,entry-spacing:4pt)}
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
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,alt:alt,..data))<nonlin-art>])
  }
  let capture-image(i)=pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[],alt:i.at("alt",default:none)))<nonlin-art>])
  let source-art(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<nonlin-art>])
    show image:capture-image
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<nonlin-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:e=>context{
    if not query(<nonlin-hidden-note>).any(m=>m.value==e.note.location()) and not query(<nonlin-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let table-body(body)=context{
    let start=here()
    counter("nonlin-local-note").update(0)
    {
      show footnote:f=>{
        counter("nonlin-local-note").step()
        context{
          let mark=str(counter("nonlin-local-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<nonlin-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<nonlin-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and (title==none or a!=number-text(title))).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,text(size:8pt,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}])))
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions
      v(6pt,weak:true)
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else if p.kind==image{
      oni-figure-layout((..p,note:none,footnotes:none))
      alt-line(meaningful-alt(p.body,p.title))
      if p.note!=none{block(p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let export-art(kind,legends:false)=context{
    let art=query(<nonlin-art>).map(x=>x.value).filter(x=>x.kind==kind)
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
  if part=="title-page"{title();title-notes();return}
  let cover()=section([Cover letter],safe("cover-letter"))
  if part=="cover-letter"{title();title-notes();cover();return}
  if part=="supplement"{
    title()
    title-notes()
    section([Supplementary material],s("supplementary"))
    refs()
    return
  }
  let front()={
    title()
    if has(s("abstract")){
    heading(numbering:none,outlined:false)[Abstract]
    block(text(size:9.75pt,weight:"bold",s("abstract")))
  }
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
    section([Teaser text],s("teaser-text"))
    v(12pt)
  }
  context{
    if measure(front(),width:178mm).height>145mm{
      set page(columns:1)
      front()
      title-notes()
      pagebreak(weak:true)
    }else{
      place(top+left,scope:"parent",float:true,clearance:6pt,block(width:100%,front()))
      title-notes()
    }
  }
  {
    art-content()
    section([Ethical statement],safe("ethics-statement"))
    section([AI use disclosure],safe("ai-declaration"))
    section([Conflicts of interest],safe("competing-interests"),required:has(s("body")))
    section([Funding],safe("funding"),required:kind=="letter" and has(s("body")))
    section([Data availability],safe("data-availability"),required:kind=="letter" and has(s("body")))
    section([Code availability],safe("code-availability"))
    section([Author contributions],safe("author-contributions"))
    section([Acknowledgements],safe("acknowledgements"))
    refs()
    section([Additional figure captions],s("figure-legends"))
    if part=="main"{
      if has(s("supplementary")){block[Supplementary material is supplied separately.]}
      if cover-available{block[Cover letter is supplied separately.]}
    }
  }
  if part=="complete"{
    set page(columns:1)
    if has(s("supplementary")){
      pagebreak(weak:true)
      section([Supplementary material],s("supplementary"))
    }
    if cover-available{pagebreak(weak:true);cover()}
  }
}
