#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:6pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):h=>block(above:6pt,below:3pt,emph(h.body))
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:14pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let identity()=if named{
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.map(a=>[
        #a.name#let ids=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1))
        #if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}
        #if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
      ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,[#super(numbering("a",i+1)) #u])}
      for a in authors{
        if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        else if has(a.at("email",default:"")){block([#a.name: #a.email])}
        for (k,label) in (("orcid","ORCID"),("address","Address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
      }
    }
    if has(s("telephone")){block([*Telephone:* #s("telephone")])}
    if has(s("fax")){block([*Fax:* #s("fax")])}
    if has(s("author-note")){s("author-note");parbreak()}
    if has(s("group-authors")){block([*Collaborative author group:* #s("group-authors")])}
  }
  let part(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k,label)=part(if named{k}else{k+"-blind"},label)
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  let front()={
    if has(s("abstract")) or meta.keywords_list.len()>0{
      set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
      if has(s("abstract")){s("abstract");parbreak()}
      if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
      pagebreak(weak:true)
    }
  }
  let main-body()={
    s("introduction")
    {
      show heading.where(level:1):h=>if lower(h.body.at("text",default:""))=="introduction"{counter(heading).update(0)}else{h}
      s("body")
    }
    if has(s("experimental")) or has(s("general-experimental-procedures")) or has(s("voucher-specimens")){
      heading[Experimental Section]
      if has(s("general-experimental-procedures")){heading(level:2)[General Experimental Procedures];s("general-experimental-procedures")}
      if has(s("voucher-specimens")){heading(level:2)[Voucher specimens];s("voucher-specimens");parbreak()}
      s("experimental")
    }
    s("tables");s("figures")
  }
  let appendix()={
    let doc=s("appendix")
    if not has(doc){return}
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let nodes=doc.at("children",default:(doc,))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);idx=1}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
        e
      }
    }
  }
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<npb-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<npb-art>])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<npb-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<npb-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body)=context{
    let start=here()
    counter("npb-table-note").update(0)
    {
      show footnote:f=>{
        counter("npb-table-note").step()
        context{
          let mark=numbering("a",counter("npb-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<npb-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<npb-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<npb-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.any(x=>x.title!=none){pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Fig.]}else{x.supplement} #x.n.] #if x.title!=none{x.title}]}
      if not legends and (i>0 or mode=="main"){pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        table-body(x.body)
      }else if not legends{
        if x.n!=none and not images-only{
          set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
          oni-figure(x.body,kind:image,caption:x.title)
        }else{align(center,x.body)}
      }else if cap!=none{block(width:100%,cap)}
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  show footnote.entry:e=>context{if not query(<npb-hidden-note>).any(m=>m.value==e.note.location()) and not query(<npb-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let disclosures()={
    heading(numbering:none)[Compliance with Ethical Standards]
    if named{
      if has(s("funding")){part("funding",[Funding])}
      else if g("no_funding",d:false){heading(numbering:none)[Funding];[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
      part("author-contributions",[Author contributions])
    }
    safe("ethics-approval",[Ethics approval])
    safe("consent",[Consent])
    safe("data-availability",[Data availability])
    let ck=if named{"competing-interests"}else{"competing-interests-blind"}
    if has(s(ck)){part(ck,[Conflict of interest])}
    else if named and g("no_competing_interests",d:false){heading(numbering:none)[Conflict of interest];[The authors declare no conflict of interest.]}
    else{heading(level:2,numbering:none)[Conflict of interest]}
    safe("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])
  }
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    part("supplementary",[Supplementary material])
  }
  if mode=="title-page"{title();identity();return}
  if mode=="cover-letter"{title();if named{identity();s("cover-letter");part("consent",[Informed consent])};return}
  let graphical()={show figure.where(kind:image):f=>f.body;s("graphical-abstract")}
  if mode=="graphical-abstract"{set page(numbering:none);graphical();return}
  if mode in ("figures","tables"){capture-art({front();main-body();appendix()},source-only:true);deferred(if mode=="tables"{table}else{image});return}
  if mode=="supplement"{title();supplement();refs();return}
  if has(s("graphical-abstract")){heading(numbering:none)[Graphical Abstract];graphical();pagebreak(weak:true);counter(figure.where(kind:image)).update(0)}
  title();identity()
  if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
  if mode=="main"{capture-art({front();main-body();appendix()})}else{front();main-body();appendix()}
  part("acknowledgements",[Acknowledgments],allow:named)
  disclosures()
  part("supplementary-note",[Electronic Supplementary Material])
  refs()
  if mode=="main"{deferred(image);deferred(table)}
  part("figure-legends",[Figure legends])
  if mode=="complete"{if has(s("supplementary")){pagebreak(weak:true);supplement()};if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}}
  else{if has(s("supplementary")){block(width:100%,above:8pt)[Electronic supplementary material is supplied separately.]};if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}}
}
