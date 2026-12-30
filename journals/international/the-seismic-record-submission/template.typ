#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let profile=g("format_profile",d:"tsr")
  let in-app=profile!="tsr"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if g("line_numbers",d:true) and mode in ("manuscript","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:13.8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"bold")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set table(stroke:none,inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(left)
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let alt-note(body,cap)={
    let vals=image-alt(body).filter(v=>v not in (none,"") and v!=plain(cap)).dedup()
    block(width:100%,[Alt text: #if vals.len()>0{vals.join("; ")}else{[Description to be supplied.]}])
  }
  let section(k,t)=if has(s(k)){heading(numbering:none,outlined:false,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:12pt,text(weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  let corresponding()=if named{
    let a=authors.find(a=>a.at("corresponding",default:false))
    if a==none and authors.len()>0{a=authors.first()}
    if a!=none{
      block([*Corresponding author:* #a.name])
      if has(g("correspondence_address")){block(g("correspondence_address"))}else if has(a.at("address",default:"")){block(a.address)}
      if has(a.at("email",default:"")){block(link("mailto:"+a.email,a.email))}
    }
  }
  let title-page()={
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{
      for a in authors{
        block(strong(a.name))
        let u=units(a)
        if u.len()>0{block(u.first())}
        for v in u.slice(calc.min(1,u.len())){block([Also at: #v])}
        if has(a.at("present_address",default:"")){block([Now at: #a.present_address])}
        if in-app and has(a.at("email",default:"")){block(link("mailto:"+a.email,a.email))}
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
      corresponding()
    }
    heading(numbering:none,outlined:false)[Declaration of Competing Interests]
    if has(safe("conflicts")){safe("conflicts")}else if g("conflict_status")=="none"{[The authors declare they have no competing interests.]}
  }
  let front()={if has(s("key-points")){section("key-points",[Key Points])};section("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}}
  let body()={
    let doc=s("body")
    let nd=if has(doc){doc.at("children",default:(doc,))}else{()}
    let seen=false
    let on=false
    for e in nd{
      if e.func()==heading and e.depth==1{
        if on and not seen{s("conclusions");seen=true}
        on=lower(e.body.at("text",default:"")) in ("conclusion","conclusions")
      }
      e
    }
    if on and not seen{s("conclusions");seen=true}
    if not seen{section("conclusions",[Conclusions])}
    s("tables");s("figures")
  }
  let data()={
    heading(numbering:none,outlined:false)[Data and Resources]
    if has(safe("data-resources")){safe("data-resources")}else if g("published_sources_only",d:false){[All data used in this paper came from published sources listed in the references.]}
    if has(safe("data-availability")){safe("data-availability")}
    if has(s("supplement-description")){s("supplement-description")}
    parbreak()
    if named and (has(s("acknowledgements")) or has(s("funding"))){heading(numbering:none)[Acknowledgments];s("acknowledgements");parbreak();s("funding")}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let table-body(body,note:none)=context{
    let saved=counter(footnote).get()
    let start=here()
    let tc=counter("tsr-table-note")
    tc.update(0)
    {
      show footnote:f=>{
        tc.step()
        context{
          let n=tc.get().first() - 1
          let mark=("*","†","‡","§","‖","#").at(calc.rem(n,6))*(calc.floor(n/6)+1)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<tsr-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,note)}
    context{for m in query(selector(<tsr-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
    counter(footnote).update(saved)
  }
  show footnote.entry:f=>context if not query(<tsr-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<tsr-hidden-note>).any(m=>m.value==f.note.location()){f}
  let capture(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<tsr-art>])
      if not source-only{notice([#f.supplement #n is supplied separately.])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<tsr-art>]);if not source-only{notice([Table is supplied separately.])}}
    show image:i=>{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<tsr-art>]);if not source-only{notice([Figure is supplied separately.])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<tsr-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k,legends:false)=context{
    let items=query(<tsr-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.len()>0{heading(numbering:none,outlined:false)[List of Figure Captions]}
      for x in items{
        if x.title!=none{block(width:100%,[*#x.supplement #x.n.* #x.title])}
        if x.note!=none{x.note}
        if x.translated!=none{x.translated}
        alt-note(x.body,x.title)
      }
      section("figure-legends",[Additional figure captions])
    }else{
      for (i,x) in items.enumerate(){
        if i>0 or mode=="complete"{pagebreak(weak:true)}
        let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,cap)}
          table-body(x.body,note:x.note)
        }else{
          if x.n!=none and x.title!=none{set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt);oni-figure(x.body,kind:image,caption:x.title)}
          else{align(center,x.body)}
          alt-note(x.body,x.title)
          if x.note!=none{x.note}
        }
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  let main-appendix()=if has(s("appendix")){
    let material=s("appendix")
    let nd=material.at("children",default:(material,))
    let cuts=range(nd.len()).filter(i=>nd.at(i).func()==heading and nd.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let finish=if cuts.len()>0{cuts.at(i+1,default:nd.len())}else{nd.len()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#(letter+str(n)))])
        counter(heading).update((i,0))
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:24pt,below:13.8pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix] and has(h.body){[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        nd.slice(start,finish).join()
      }
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplement",[Supplemental Material])
    if not in-app and has(s("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:(..ns)=>[Appendix #numbering("A",ns.pos().first())])
      let nd=s("appendix").at("children",default:(s("appendix"),))
      if not nd.any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix A]}
      s("appendix")
    }
  }
  if mode=="title"{title-page();return}
  if mode=="supplement"{title();supplement();refs();return}
  if mode=="cover"{title();if named{s("cover-letter")};return}
  if mode=="response"{title();if named{s("reviewer-response")};return}
  if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    capture({front();body();if in-app{main-appendix()}},source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="legends")
    if mode=="figures"{section("figure-legends",[Additional figure captions])}
    return
  }
  title-page()
  pagebreak(weak:true)
  front()
  capture(body())
  data()
  refs()
  corresponding()
  if not in-app{deferred(image,legends:true)}else if has(s("figure-legends")){notice([Additional figure captions are supplied with the figure files.])}
  if mode=="complete"{
    deferred(table)
    deferred(image)
    if in-app{capture(main-appendix())}
    if in-app{section("figure-legends",[Additional figure captions])}
    if (not in-app and has(s("appendix"))) or has(s("supplement")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
    if named and has(s("reviewer-response")){pagebreak(weak:true);section("reviewer-response",[Response to reviewers])}
  }else{
    if in-app{capture(main-appendix())}
    if (not in-app and has(s("appendix"))) or has(s("supplement")){notice([Supplemental material is supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
    if named and has(s("reviewer-response")){notice([The response to reviewers is supplied separately.])}
  }
}
