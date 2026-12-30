#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"complete")
  let ajrcmb=m("journal_profile",default:"annalsats")=="ajrcmb"
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial","Liberation Sans")+latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("complete","main"){"1"}else{none},numbering-scope:"document",number-clearance:9pt)
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show table:set par.line(numbering:none)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show footnote:f=>h(0.25em)+[(#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry:none
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
      ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"))

    }
  }
  let abstract()={
    let parts=(("abstract-rationale",[Rationale:]),("abstract-objectives",[Objectives:]),("abstract-methods",[Methods:]),("abstract-results",if ajrcmb{[Measurements and Main Results:]}else{[Results:]}),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in parts{field(label,s(k))}
    }
    field([Abstract word count:],m("abstract_word_count"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declarations()={
    if named{heading(numbering:none,[Author contributions]);s("author-contributions");parbreak()}
    if named or has(safe("conflict-of-interest")){
      heading(numbering:none,[Conflicts of interest])
      if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("no_conflict",default:false){[None declared.]}
      parbreak()
    }
    if named or has(safe("funding")){
      heading(numbering:none,[Funding])
      if has(safe("funding")){safe("funding")}else if named and m("no_funding",default:false){[None declared.]}
      parbreak()
    }
    if named{part("acknowledgements",[Acknowledgments])}
    for (k,label) in (("data-availability",[Data availability]),("ethics",[Ethical approval]),("consent",[Patient consent]),("trial-registration",[Clinical trial registration]),("permission-statement",[Permission to reproduce material])){
      if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
    }
    if ajrcmb{heading(numbering:none,[Clinical Relevance]);s("clinical-relevance");parbreak()}else{part("clinical-relevance",[Clinical Relevance])}
  }
  let details()={
    title();signatures()
    field([Short title:],m("short_title"));field([Text word count:],m("text_word_count"))
    if named{part("author-notes",[Authorship Notes])}
    declarations()
  }
  let clean-body()={s("body");s("tables");s("figures")}
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(body,title)={
    let values=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
    block(width:100%,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}])
  }
  let alt-layout(p)=if p.kind!=image{oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(p.body,p.title)
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  show:oni-figures.with(layout:alt-layout)
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures.with(layout:alt-layout)
    let collect(f)=context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ats-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} appears after References.])}
    }
    show figure.where(kind:table):f=>collect(f)
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ats-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show figure.where(kind:image):f=>collect(f)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ats-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<ats-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ats-note").update(0)
      {
        show footnote:f=>{counter("ats-note").step();context{let n=counter("ats-note").get().first();let symbols=("*","†","‡","§","||","¶");let mark=symbols.at(calc.rem(n - 1,6)) * (calc.floor((n - 1)/6)+1);[#super(mark)#metadata((loc:f.location(),table:i,mark:mark,body:f.body))<ats-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<ats-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        alt-line(p.body,p.title)
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Online Supplement]);pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("appendix",[Appendix]);part("supplementary",[Supplementary Material])
    if mode=="supplement"{refs()}
  }
  let graphical()={show:oni-figures;set figure(numbering:none);part("graphical-abstract",[Graphical Abstract])}
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="graphical"{graphical()}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover Letter])}}
  else{
    details()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    abstract()
    if has(s("abstract")) or ("abstract-rationale","abstract-objectives","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    capture(clean-body())
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<ats-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    part("figure-legends",[Additional Figure Legends])
    if mode=="complete"{
      graphical()
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if named{part("cover-letter",[Cover Letter])}
    }else{
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
