#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let blind=meta.is_blind
  let mode=m("document_mode",d:"main")
  let people=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let designated=people.filter(a=>a.at("corresponding",default:false))
  let explicit=people.filter(a=>a.name==m("corresponding_author"))
  let email-bearing=people.filter(a=>has(a.at("email",default:"")))
  let contact=if explicit.len()>0{explicit.first()}else if designated.len()>0{designated.first()}else if email-bearing.len()>0{email-bearing.first()}else{none}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:15.6pt)
  show heading.where(level:2):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set math.equation(numbering:"(1)")
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:e=>context{if not query(<ric-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let start=here()
    counter("ric-table-note").update(0)
    {
      show footnote:f=>{counter("ric-table-note").step();context{let mark=numbering("a",counter("ric-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ric-table-note>]}}
      body
    }
    context{for m in query(selector(<ric-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show: oni-figures.with(layout:p=>if p.kind==table{p.words;p.captions;table-body(p.body);if p.note!=none{block(width:100%,above:4pt,p.note)};p.footnotes}else{oni-figure-layout(p)})
  let field(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let front()={
    [Original Article]
    block(width:100%,above:12pt,below:12pt,strong(meta.title))
    if people.len()>0{
      block(width:100%)[#people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a==contact{super("*")}#if has(a.at("present_address",default:"")) or has(a.at("note",default:"")){if a==contact{super(",")};footnote([#if has(a.at("present_address",default:"")){[Present address: #a.present_address]}#if has(a.at("note",default:"")){if has(a.at("present_address",default:"")){[; ]};a.note}])}]).join(", ")]
      for (i,u) in orgs.enumerate(){block(width:100%)[#super(numbering("a",i+1))#u]}
    }
    if not blind{
      if has(m("group_author")){block(width:100%)[On behalf of #m("group_author")]}
      for (lab,k,ak) in (([Corresponding author:],"corresponding_author","name"),([Postal address:],"corresponding_address","address"),([Telephone:],"corresponding_phone","phone"),([Email:],"corresponding_email","email")){
        let value=if has(m(k)){m(k)}else if contact!=none{contact.at(ak,default:"")}else{""}
        if has(value){block(width:100%)[#strong(lab) #value]}
      }
      if has(m("present_address")) and not people.any(a=>a.at("present_address",default:"")==m("present_address")){block(width:100%)[#strong[Present address:] #m("present_address")]}
    }
  }
  let abstract()={
    let c=(s("abstract-conclusion"),s("abstract-conclusions")).filter(has).join([ ])
    let parts=(([Background:],"abstract-background"),([Objective:],"abstract-objective"),([Methods:],"abstract-methods"),([Results:],"abstract-results"))
    if has(s("abstract")) or has(c) or parts.any(x=>has(s(x.last()))){
      heading([Abstract])
      s("abstract")
      for (lab,k) in parts{if has(s(k)){block(width:100%)[#strong(lab) #s(k)]}}
      if has(c){block(width:100%)[#strong[Conclusions:] #c]}
    }
    if has(m("trial_registration")){block(width:100%)[#strong[Trial registration:] #m("trial_registration")]}
    if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
  }
  let narrative()={
    field([Introduction],s("introduction"))
    if has(s("methods")) or has(s("statistics")) or has(safe("ethics")){
      heading([Materials and Methods])
      s("methods")
      field([Statistical Analysis],s("statistics"))
      if has(safe("ethics")){block(width:100%)[#strong[Ethical approval:] #safe("ethics")]}
    }
    s("body")
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
    s("figures")
    s("tables")
    let fund=if blind{none}else{s("funding")}
    field([Funding],if has(fund){fund}else if m("no_funding",d:false){[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]})
    field([Conflicts of interest],safe("conflict-of-interest"))
    field([Data availability],safe("data-availability"))
    if not blind{field([Author contributions],s("author-contributions"))}
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],safe("ai-disclosure"))
    field([Ethical Considerations],safe("ethics"))
    if not blind{field([Acknowledgments],s("acknowledgements"))}
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading([References])
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  let art(f,prompt:true)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let label=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((label:label,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<ric-art>])
    if prompt and mode=="main"{block(width:100%)[Fig. #label: upload its original image separately. The legend follows the manuscript.]}
  }
  let capture(content,prompt:true)={
    show figure.where(kind:image):f=>art(f,prompt:prompt)
    content
  }
  let replay(images:false)=context{
    let items=query(<ric-art>).map(x=>x.value)
    if items.len()>0{
      pagebreak(weak:true)
      set par.line(numbering:none)
      heading([Figure legends])
    }
    for p in items{
      if p.label!=none{block(width:100%,sticky:true,below:6pt)[#strong[Fig. #p.label.] #p.title]}
      if images{align(center,p.body)}
      if has(p.translated){p.translated}
      if has(p.note){p.note}
      if has(p.footnotes){p.footnotes}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    let ap=s("appendix")
    if not ap.at("children",default:(ap,)).any(h=>h.func()==heading and h.at("depth",default:1)==1){heading(level:1)[Supplementary details]}
    capture(ap)
  }
  let supplementary()=if has(s("supplementary")){
    heading([Supplementary information])
    set par.line(numbering:none)
    show figure.where(kind:image):set figure(numbering:"S1",supplement:[Figure])
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    s("supplementary")
  }
  if mode=="cover"{
    if not blind{front();s("cover-letter")}else{block(width:100%,strong(meta.title))}
  }else if mode=="ethics"{
    block(width:100%,strong(meta.title))
    field([Declaration of competing interests],safe("conflict-of-interest"))
  }else if mode=="supplement"{
    block(width:100%,strong(meta.title))
    supplementary()
  }else{
    {
      set page(numbering:none)
      front()
    }
    if has(s("abstract")) or ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions","body","introduction","methods","statistics","results","discussion","conclusions","acknowledgements","funding","bibliography","figures","tables","figure-legends","appendix","supplementary","ethics","ethics-blind","conflict-of-interest","conflict-of-interest-blind","ai-disclosure","ai-disclosure-blind","cover-letter","data-availability","data-availability-blind","author-contributions").any(k=>has(s(k))) or meta.keywords_list.len()>0 or m("no_funding",d:false) or has(m("trial_registration")){
      pagebreak(weak:true)
      set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right) if m("line_numbers",d:false)
      abstract()
      capture(narrative())
      refs()
      appendix()
      set par.line(numbering:none)
      replay(images:mode=="complete")
      field([Additional figure legends],s("figure-legends"))
      if mode=="complete"{supplementary();if not blind{field([Cover letter],s("cover-letter"))}}
      else{
        if has(s("supplementary")){block(width:100%)[The supporting material is included in the Supplementary material export.]}
        if has(safe("conflict-of-interest")){block(width:100%)[Use the publisher's declarations tool to submit the competing interests declaration.]}
        if not blind and has(s("cover-letter")){block(width:100%)[The cover letter is in the Cover letter export.]}
      }
    }
  }
}
