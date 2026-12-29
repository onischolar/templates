#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"complete")
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=8.7pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if out=="figures"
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
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    if named{
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let us=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        if us.len()>0{super(us.join(","))}
        if a.at("corresponding",default:false){super("*")}
      }
      parbreak()
      pair([Collaborative author group],m("group_name"))
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"))
      if has(s("contact-details")){s("contact-details");parbreak()}
      if not complete{field([Acknowledgements],s("acknowledgements"))}
      if not complete{field([Collaborative group members],s("group-members"))}
    }
  }
  let article-front()={
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    if named and not complete and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
  }
  let abstract()={
    let rows=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,l) in rows{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-content()={s("body");s("tables");s("figures")}
  let statements()={
    heading(numbering:none)[Declarations]
    let rows=(("ethics",[Ethics approval and consent to participate]),("consent",[Consent for publication]),("data-availability",[Availability of data and materials]),("competing-interests",[Conflict of interest]),("funding",[Funding]),("author-contributions",[Authors' contributions]),("acknowledgements",[Acknowledgements]))
    for (k,l) in rows{
      if k!="acknowledgements" or named{
        heading(numbering:none,level:2,l)
        let v=if k=="acknowledgements"{s(k)}else{priv(k)}
        if has(v){v}else{[Not applicable]}
        if k=="acknowledgements" and named and has(s("group-members")){parbreak();s("group-members")}
        parbreak()
      }
    }
    if named{field([Authors' information],s("author-information"),level:2)}
    field([AI disclosure],priv("ai-declaration"),level:2)
  }
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let capture(content,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<burns-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n artwork supplied separately.])}
      }
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show figure.where(kind:table):none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<burns-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if out!="figures" or not query(<burns-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(legends:false)=context{
    for (i,p) in query(<burns-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends{align(center,p.body)}
      block(width:100%,above:lead,below:4pt,sticky:true,[*#p.supplement #p.n.* #p.title])
      if p.translated!=none{block(p.translated)}
      let values=meaningful-alt(p.body,p.title)
      block(width:100%,above:4pt,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}])
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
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
  if out=="title"{title()}
  else if out=="highlights"{heading(numbering:none)[Highlights];s("highlights")}
  else if out=="figures"{capture(body-content(),source-only:true);replay();if has(s("figure-legends")){s("figure-legends")}}
  else if out=="supplement"{appendix();supplement();references()}
  else{
    if complete{title();pagebreak(weak:true)}
    article-front()
    abstract()
    capture(body-content())
    statements()
    references()
    context if query(<burns-art>).len()>0 or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(legends:not complete);s("figure-legends")
    }
    if complete{
      if has(s("highlights")){pagebreak(weak:true);field([Highlights],s("highlights"))}
      if has(s("appendix")) or has(s("supplement")){pagebreak(weak:true);appendix();supplement()}
    }else{
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if has(s("appendix")) or has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
