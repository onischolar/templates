#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"manuscript")
  let complete=out=="complete"
  let crm=m("journal_profile",default:"orl")=="crm-research"
  let nim=m("journal_profile",default:"orl")=="nim-research"
  let shared=nim or crm or m("journal_profile",default:"orl")=="brc-sfn-research"
  let numbered=m("line_numbers",default:"auto")=="on" or (crm and m("line_numbers",default:"auto")=="auto")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=7.98pt
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,x:25mm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,lang:"en",region:"US",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:("Cambria",)+latin-serif,size:13pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(size:11pt)
  set table(align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt)
  set footnote.entry(separator:none) if out=="figures"
  show table:set par.line(numbering:none) if numbered
  show figure:set par.line(numbering:none) if numbered
  show footnote.entry:set par.line(numbering:none) if numbered
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()={
    block(text(font:("Cambria",)+latin-serif,size:14pt,weight:"bold",style:"italic",m("article_type",default:"Research Article")))
    if has(meta.title){block(width:100%,sticky:true,text(font:("Cambria",)+latin-serif,size:14pt,weight:"bold",style:"italic",meta.title))}
    if named{
      let chosen=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      let eq=m("equal_contributor_names").split(regex("\s*;\s*"))
      let eq-first=authors.find(a=>a.name in eq)
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        if us.len()>0{super(us.join(","))}
        if a.at("corresponding",default:false) or shared and chosen.len()==0 and a==fallback{super("*")}
        if has(s("equal-contribution")) and a.name in eq{if a==eq-first{footnote(numbering:n=>"†",s("equal-contribution"))}else{super("†")}}
      }
      if has(s("equal-contribution")) and eq-first==none{parbreak();field([Equal contributions],s("equal-contribution"))}
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let fallback=authors.find(a=>has(a.at("email",default:"")));if fallback!=none{corr=(fallback,)}}
      for a in corr{
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      pair([Fax],m("correspondence_fax"))
      pair([Short title],m("running_title"))
      if has(s("contact-details")){s("contact-details");parbreak()}
      for a in authors{if has(a.at("orcid",default:"")){pair([ORCID],[#a.name: #a.orcid])}}
      for a in authors{if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}}
      pair([Present address],m("present_address"))
    }
  }
  let abstract()={
    let kind=m("article_type",default:"Research Article")
    let intro=s("abstract-objectives")
    let result=s("abstract-results")
    let method=s("abstract-methods")
    let conclusion=s("abstract-conclusions")
    let discussion=s("abstract-discussion")
    let summary=s("abstract-summary")
    let keymsg=s("abstract-key-messages")
    let casepart=s("abstract-case-presentation")
    let groups=if kind=="Review Article"{(([Background],intro),([Summary],(summary,method,result,discussion,casepart).filter(has).join([ ])),([Key Messages],(keymsg,conclusion).filter(has).join([ ])))}else if kind=="Case Report"{(([Introduction],intro),([Case Presentation(s)],(casepart,method,result,summary,discussion).filter(has).join([ ])),([Conclusion],(conclusion,keymsg).filter(has).join([ ])))}else if kind=="Methods Article"{(([Introduction],intro),([Methods],(method,casepart).filter(has).join([ ])),([Conclusion],(result,discussion,summary,keymsg,conclusion).filter(has).join([ ])))}else{(([Introduction],intro),([Methods],(method,casepart).filter(has).join([ ])),([Results],(result,summary,discussion).filter(has).join([ ])),([Conclusion],(conclusion,keymsg).filter(has).join([ ])))}
    if has(s("abstract")) or groups.any(p=>has(p.last())) or has(priv("trial-registration")) or has(priv("abstract-data-registration")){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for p in groups{if has(p.last()){pair(p.first(),p.last())}}
      pair([Trial registration],priv("trial-registration"))
      pair([Data repository registration],priv("abstract-data-registration"))
    }
    if nim and meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([Lay summary],s("lay-summary"))
  }
  let defer-tables(content)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      pdf.artifact([#metadata((n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<orl-table>])
      block(width:100%,above:4pt,below:4pt,[#f.supplement #if n!=none{n} appears at the end of the manuscript.])
    }
    show table:t=>pdf.artifact([#metadata((n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<orl-table> Table appears at the end of the manuscript.])
    content
  }
  let replay-tables()=context{
    for (i,p) in query(<orl-table>).map(m=>m.value).enumerate(){
      pagebreak(weak:true)
      if p.n!=none or p.title!=none{block(width:100%,sticky:true,[*#p.supplement #p.n.* #p.title])}
      p.body
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let body-content()={
    if shared and has(priv("ai-declaration")){
      let doc=s("body")
      let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
      let i=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
      if i==none{doc;field([AI disclosure],priv("ai-declaration"),level:2)}
      else{
        let next=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1)
        let end=if next==none{nodes.len()}else{i+1+next}
        nodes.slice(0,end).join();field([AI disclosure],priv("ai-declaration"),level:2);nodes.slice(end).join()
      }
    }else{s("body")}
    s("tables");s("figures");field([Additional figure legends],s("figure-legends"))
  }
  let statements()={
    heading(numbering:none)[Statements]
    if named{field([Acknowledgement],s("acknowledgements"),level:2)}
    if nim{heading(numbering:none,level:2)[Funding];if has(priv("funding")){priv("funding")}else if named and m("no_funding",default:false){[None declared.]};parbreak()}
    heading(numbering:none,level:2)[Statement of Ethics]
    for k in ("ethics","consent","consent-publication"){if has(priv(k)){priv(k);parbreak()}}
    heading(numbering:none,level:2)[Conflict of Interest Statement]
    if has(priv("competing-interests")){priv("competing-interests")}else if named and m("no_competing_interests",default:false){[The authors declare no conflicts of interest.]}
    parbreak()
    if not nim{
      heading(numbering:none,level:2)[Funding Sources]
      if has(priv("funding")){priv("funding")}else if named and m("no_funding",default:false){if shared{[None declared.]}else{[No funding was received.]}}
      parbreak()
    }
    heading(numbering:none,level:2)[Author Contributions]
    if named and has(s("author-contributions")){s("author-contributions");parbreak()}else if nim and not named and has(priv("author-contributions")){priv("author-contributions");parbreak()}
    heading(numbering:none,level:2)[Data Availability Statement]
    if has(priv("data-availability")){priv("data-availability");parbreak()}
    if not shared{field([AI disclosure],priv("ai-declaration"),level:2)}
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<orl-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n artwork supplied separately.])}
      }
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show figure.where(kind:table):none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<orl-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if out!="figures" or not query(<orl-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(legends:false)=context{
    for (i,p) in query(<orl-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends{align(center,p.body)}
      block(width:100%,above:lead,below:4pt,sticky:true,[*#p.supplement #p.n.* #p.title])
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let references()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead+6pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let a=s("appendix")
    let items=a.at("children",default:(a,))
    let cuts=items.enumerate().filter(((i,x))=>x.func()==heading and x.depth==1).map(((i,x))=>i)
    let starts=if cuts.len()==0{(0,)}else{cuts}
    if cuts.len()>0 and cuts.first()>0{items.slice(0,cuts.first()).join()}
    for (i,from) in starts.enumerate(){
      let to=starts.at(i+1,default:items.len())
      let letter=numbering("A",i+1)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:n=>letter+"."+str(n))
      set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
      if items.at(from).func()!=heading or items.at(from).depth!=1{heading[Additional material]}
      items.slice(from,to).join()
    }
  }
  let supplement()=if has(s("supplement")){
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplement"))
  }
  if out=="title"{title();if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}}
  else if out=="graphical"{s("graphical-abstract")}
  else if out=="cover"{heading(numbering:none)[Cover letter];if named{s("cover-letter");if shared{field([AI disclosure],s("ai-declaration"),level:2)}}}
  else if out=="figures"{capture({s("body");s("tables");s("figures");appendix()},source-only:true);replay();if has(s("figure-legends")){s("figure-legends")}}
  else if out=="supplement"{supplement();references()}
  else{
    title()
    if not nim and meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    if has(s("abstract")) or has(s("abstract-objectives")) or has(s("abstract-methods")) or has(s("abstract-results")) or has(s("abstract-conclusions")) or has(s("abstract-summary")) or has(s("abstract-key-messages")){pagebreak(weak:true)}
    set par.line(numbering:"1",numbering-scope:"document",number-clearance:8pt) if numbered
    abstract()
    if has(s("body")){pagebreak(weak:true)}
    defer-tables(body-content())
    if has(s("body")){pagebreak(weak:true)}
    statements()
    set par.line(numbering:none) if numbered
    if has(s("graphical-abstract")){
      if complete{field([Graphical abstract],s("graphical-abstract"))}else{[Graphical abstract is supplied separately.];parbreak()}
    }
    if not complete and has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
    references()
    defer-tables(appendix())
    replay-tables()
    if complete{
      if has(s("supplement")){pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"));if shared{field([AI disclosure],s("ai-declaration"),level:2)}}
    }
  }
}
