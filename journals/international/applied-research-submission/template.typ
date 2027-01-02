#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"research")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0{
    let fallback=authors.filter(a=>has(a.at("email",default:"")))
    contacts=fallback.slice(0,calc.min(1,fallback.len()))
  }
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
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(l,v,required:false)=if required or has(v){heading(numbering:none,outlined:false,l);if has(v){v;parbreak()}}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title(compact:false)={
    if not compact and has(meta.title){block(if article=="review"{[Review]}else if article=="perspective"{[Perspective]}else if article=="application"{[Application Note]}else{[Research Article]})}
    if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #a.name#if not compact and units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if contacts.contains(a){super("*")}#if not compact and has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if not compact and has(a.at("note",default:"")){footnote(a.note)}
      ]).join(", "))
      if not compact{
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
        for a in contacts{pair([Corresponding author],[#a.name #a.at("email",default:"")])}
        for a in authors{
          let details=(
            if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){[Address: #a.address]},
            if not contacts.contains(a) and has(a.at("email",default:"")){[Email: #a.email]},
            if has(a.at("orcid",default:"")){[ORCID: #a.orcid]},
          ).filter(has)
          if details.len()>0{block(width:100%,[#a.name: #details.join([; ])])}
        }
        s("author-note")
        s("group-authorship")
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
      counter(heading).update(0)
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  let body()={
    s("body")
    for (k,l) in (("introduction","Introduction"),("methods","Methods"),("results","Results"),("conclusions",if article=="review"{"Summary and Outlook"}else{"Conclusions"})){
      if has(s(k)){heading(l);s(k);parbreak()}
    }
    s("figures")
    s("tables")
    appendix()
  }
  let capture-figure(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{(body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes)}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,..d))<appl-art>])
  }
  let capture-image(i)=pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,translated:none,note:none,footnotes:[]))<appl-art>])
  let capture-table(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:[]))<appl-art>])
  let capture(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):capture-figure
    show image:capture-image
    show table:capture-table
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<appl-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<appl-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let art(kind,legends:false)=context{
    let items=query(<appl-art>).map(x=>x.value).filter(x=>x.kind==kind)
    if legends and items.len()>0{heading(numbering:none,if kind==image{[Figure legends]}else{[Table legends]})}
    for (i,p) in items.enumerate(){
      if not legends and i > 0{pagebreak(weak:true)}
      let cap=if p.n!=none or has(p.title){[#p.supplement #p.n. #p.title]}
      if kind==table and not legends and has(cap){block(width:100%,sticky:true,cap)}
      if not legends{if kind==table{p.body}else{align(center,p.body)}}
      if (kind==image or legends) and has(cap){block(width:100%,cap)}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      p.footnotes
    }
  }
  let supplement()={
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    section([Supporting information],s("supporting-information"))
  }
  let toc()={
    title(compact:true)
    if has(s("toc-text")){s("toc-text");parbreak()}
    if has(s("toc-graphic")){
      set image(width:50mm,height:60mm,fit:"contain")
      show figure:f=>f.body
      align(center,s("toc-graphic"))
    }
  }
  if part in ("figures","tables","legends"){
    capture(body(),source-only:true)
    if part=="legends"{art(image,legends:true);art(table,legends:true)}
    else{art(if part=="tables"{table}else{image})}
    return
  }
  if part=="toc"{toc();return}
  if part=="title-page"{title();return}
  if part=="cover-letter"{title();if named{section([Cover letter],s("cover-letter"))};return}
  if part=="supporting-information"{title();supplement();refs();return}
  title()
  section([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  if part=="main-separated"{capture(body())}else{body()}
  if named{section([Acknowledgements],s("acknowledgements"))}
  section([Funding],safe("funding"))
  section([Conflict of interest],safe("competing-interests"),required:true)
  section([Data availability statement],safe("data-availability"),required:true)
  section([Ethics approval],safe("ethics-statement"))
  section([Consent],safe("consent"))
  section([Permissions],safe("permissions"))
  section([Registration],safe("registration"))
  section([Author contributions],safe("author-contributions"))
  section([AI declaration],safe("ai-declaration"))
  refs()
  if part=="main-separated"{art(image,legends:true);art(table,legends:true)}
  if named and has(s("author-biographies")){section([Author biographies],s("author-biographies"))}
  if named and has(s("author-portraits")){section([Author portraits],s("author-portraits"))}
  if part=="complete"{
    if has(s("supporting-information")){pagebreak(weak:true);supplement()}
    if has(s("toc-text")) or has(s("toc-graphic")){pagebreak(weak:true);toc()}
    if named{section([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supporting-information")){block[Supporting information is supplied separately.]}
    if has(s("toc-text")) or has(s("toc-graphic")){block[Table-of-contents entry is supplied separately for review.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
