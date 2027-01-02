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
  let journal=g("target_journal",d:"nonlinearity")
  let jpa=journal=="jpa"
  let material=journal in ("2dm","jpm","sms","nano","fpe")
  let kind=g("article_type",d:"paper")
  let justified=jpa or journal in ("sms","fpe")
  let justification=if justified and named{s("justification-statement")}else{none}
  let cover-fields=(("New results or developments","cover-new-results"),("Timeliness","cover-timeliness"),("Significance","cover-significance"))
  let cover-available=if material{has(safe("cover-letter")) or cover-fields.any(x=>has(safe(x.at(1))))}else{named and has(s("cover-letter"))}
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let mails=authors.filter(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()>0{marked}else{mails.slice(0,calc.min(1,mails.len()))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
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
    if jpa and kind=="letter"{block[Letter]}
    if material{
      let labels=(paper:[Research Paper],letter:[Letter],technical:[Technical Note],review:[Topical Review],perspective:[Perspective],tutorial:[Tutorial],roadmap:[Roadmap],comment:[Comment])
      block(labels.at(kind,default:[Research Paper]))
    }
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
  if part=="justification"{title();if justified and named{section([Justification statement],justification)};return}
  if part=="title-page"{title();return}
  if part=="graphical-abstract"{s("graphical-abstract");return}
  let cover()={
    if material{
      section([Cover letter],safe("cover-letter"))
      for (l,k) in cover-fields{section(l,safe(k))}
    }else if named{section([Cover letter],s("cover-letter"))}
  }
  if part=="cover-letter"{title();cover();return}
  if part=="supplement"{
    title()
    if has(g("supplement_title")){heading(numbering:none,outlined:false,g("supplement_title"))}
    if has(g("supplement_description")){block(g("supplement_description"))}
    section([Supplementary material],s("supplementary"))
    refs()
    return
  }
  title()
  section([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  art-content()
  section([Ethical statement],safe("ethics-statement"))
  section([AI use disclosure],safe("ai-declaration"))
  section([Data availability],safe("data-availability"))
  section([Code availability],safe("code-availability"))
  let ack=if named{s("acknowledgements")}else{s("acknowledgements-blind")}
  let fund=if named{s("funding")}else{none}
  let contrib=if named{s("author-contributions")}else{s("author-contributions-blind")}
  let coi=safe("competing-interests")
  if (ack,fund,contrib,coi).any(has){
    heading(numbering:none,outlined:false)[Acknowledgements]
    if has(ack){ack;parbreak()}
    if has(fund){pair([Funding],fund)}
    if has(contrib){pair([Author contributions],contrib)}
    if has(coi){pair([Conflict of interest],coi)}
  }
  refs()
  section([Additional figure captions],s("figure-legends"))
  if part=="complete"{
    if has(s("supplementary")){
      pagebreak(weak:true)
      if has(g("supplement_title")){heading(numbering:none,outlined:false,g("supplement_title"))}
      if has(g("supplement_description")){block(g("supplement_description"))}
      section([Supplementary material],s("supplementary"))
    }
    if has(justification){pagebreak(weak:true);section([Justification statement],justification)}
    if cover-available{pagebreak(weak:true);cover()}
    if has(s("graphical-abstract")){pagebreak(weak:true);section([Graphical abstract],s("graphical-abstract"))}
  }else{
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
    if has(justification){block[The justification statement is supplied separately.]}
    if cover-available{block[Cover letter is supplied separately.]}
    if has(s("graphical-abstract")){block[The graphical abstract accompanies the original submission separately as a source file.]}
  }
}
