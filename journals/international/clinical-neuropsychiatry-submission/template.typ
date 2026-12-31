#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left,quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_mode",default:"main")
  let kind=m("article_type",default:"research")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","complete") {"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show figure:set align(left)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context if c.kind in (table,image){
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(left,[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)])
    })
  }else{c}
  set figure(gap:6pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<cn-table-note>).any(x=>x.value.loc==e.note.location()){e}
  let table-layout(p)=if p.kind!=table{oni-figure-layout(p)}else{context{
    let origin=here()
    let c=counter("cn-table-note")
    c.update(0)
    p.words
    p.captions
    {
      show footnote:f=>{c.step();context{
        let n=numbering("a",c.get().first())
        [#super(n)#metadata((loc:f.location(),origin:origin,mark:n,body:f.body))<cn-table-note>]
      }}
      p.body
    }
    if p.note!=none{block(above:3pt,p.note)}
    for item in query(<cn-table-note>).filter(x=>x.value.origin==origin){
      block(width:100%,above:3pt,{set text(size:10pt);set par(first-line-indent:0pt,leading:2pt);[#super(item.value.mark) #item.value.body]})
    }
    p.footnotes
  }}
  show:oni-figures.with(layout:table-layout)
  set math.equation(numbering:"(1)")
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let field(label,v,required:false)=if has(v) or required{block(width:100%,{set par(first-line-indent:0pt);[*#label* #v]})}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let author-info(full:false)=if named and authors.len()>0{
    set par(first-line-indent:0pt)
    align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]));parbreak()
    for (i,u) in orgs.enumerate(){align(center,[#super(str(i+1)) #u]);parbreak()}
    if full{
      for a in authors{field([Author contact:],if has(a.at("email",default:"")){[#a.name — #a.email]}else{a.name});if has(a.at("orcid",default:"")){field([ORCID:],a.orcid)};if has(a.at("present_address",default:"")){field([Present address:],a.present_address)}}
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));corr=e.slice(0,calc.min(1,e.len()))}
      for a in corr{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let cover()={
    title()
    if named{
      author-info(full:true)
      heading[Cover Letter]
      s("cover-letter")
      field([Role of Funding Sources:],s("funding"),required:true)
      field([Conflicts of Interest:],s("conflict-of-interest"),required:true)
      field([Ethics Statement:],s("ethics"))
      field([Informed consent:],s("consent"))
      field([Acknowledgments:],s("acknowledgements"))
      field([AI use percentage:],m("ai_use_percentage"),required:true)
      field([AI disclosure:],s("ai-disclosure"),required:true)
      field([Author contributions:],s("author-contributions"))
    }
  }
  let abs()={
    let parts=(("abstract-objective",[Objective:]),("abstract-methods",[Method:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))) or has(s("body")){
      heading[Abstract]
      set par(first-line-indent:0pt)
      if has(s("abstract")){s("abstract");parbreak()}
      let raw=if has(s("abstract")){lower(number-text(s("abstract")))}else{""}
      for (k,label) in parts{
        if kind in ("research","review"){
          if has(s(k)) or not raw.contains(lower(number-text(label))){field(label,s(k),required:true)}
        }else if has(s(k)){s(k);parbreak()}
      }
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let app()=if has(s("appendix")){
    pagebreak(weak:true)
    set heading(numbering:none)
    let doc=s("appendix")
    let items=doc.at("children",default:(doc,))
    let c=counter("cn-appendix")
    c.update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>[#numbering("A",calc.max(1,c.get().first()))#n])
    show heading.where(level:1):h=>{
      c.step()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      context{[#strong[Appendix #numbering("A",c.get().first())] #linebreak()#h]}
    }
    if not items.any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    oni-run-in-headings(doc)
  }
  let supp()=if has(s("supplementary")){heading[Supplementary material];counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");s("supplementary")}
  if mode=="cover"{set par.line(numbering:none);cover()}
  else if mode=="supplement"{set par.line(numbering:none);title();supp();refs()}
  else{
    title();if named{author-info()}
    abs()
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("figures");s("tables")
    if not named{
      field([Conflicts of Interest:],safe("conflict-of-interest"))
      field([Ethics Statement:],safe("ethics"))
      field([Informed consent:],safe("consent"))
      field([AI disclosure:],safe("ai-disclosure"))
    }
    refs()
    app()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named{pagebreak(weak:true);set par.line(numbering:none);cover()}
    }else{
      if has(s("supplementary")){[Supplementary materials are supplied separately.];parbreak()}
      if named and (has(m("ai_use_percentage")) or ("cover-letter","funding","conflict-of-interest","ethics","consent","acknowledgements","ai-disclosure","author-contributions").any(k=>has(s(k)))){[The cover letter and title page are supplied separately.];parbreak()}
    }
  }
}
