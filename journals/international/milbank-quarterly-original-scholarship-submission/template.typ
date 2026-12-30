#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",d:"complete")
  let lead=15.6pt
  let kind=m("article_kind",d:"scholarship")
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  set par.line(numbering:if m("line_numbers",d:true) and mode in ("complete","main","title"){"1"}else{none},numbering-scope:"document",number-clearance:9pt)
  show table:set par.line(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote:f=>h(0.25em)+[(#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry:none
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("present_address",default:"")){field([Present address (#a.name)],a.present_address)}
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name)}
    field([Correspondence address],m("correspondence_address"))
    field([Correspondence phone],m("correspondence_phone"));field([Academic degrees],m("author_degrees"))
  }
  let details()={
    title();signatures();field([Article type],if kind=="perspective"{[Perspective]}else{[Original Scholarship]});field([Text word count],m("word_count"))
    if named{
      if has(s("acknowledgements")) or has(s("funding")) or has(s("conflict-of-interest")){heading(numbering:none,[Acknowledgments]);s("acknowledgements");parbreak();field([Funding],s("funding"));field([Conflicts of Interest],s("conflict-of-interest"))}
    }
  }
  let abstract()={
    if has(s("policy-points")){part("policy-points",[Policy Points])}
    let pairs=(("abstract-context",[Context]),("abstract-methods",[Methods]),("abstract-findings",[Findings]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{field(l,s(k))}
    }
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let method-statements()={
    for (k,label) in (("ai-disclosure",[Use of AI]),("ethics",[Ethical approval]),("consent",[Consent])){
      if has(safe(k)){field(label,safe(k))}
    }
  }
  let declarations()={
    if has(safe("data-availability")){heading(numbering:none,[Data Availability]);safe("data-availability");parbreak()}
    if not named{
      if has(safe("funding")){field([Funding],safe("funding"))}
      if has(safe("conflict-of-interest")){field([Conflicts of Interest],safe("conflict-of-interest"))}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<milq-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #[follows References.]])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<milq-art> #if not only and markers{[Unnumbered table follows References.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<milq-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<milq-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("milq-note").update(0)
      {
        show footnote:f=>{counter("milq-note").step();context{let n=numbering("a",counter("milq-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<milq-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<milq-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      counter("milq-figure-note").update(0)
      {
        show footnote:f=>{counter("milq-figure-note").step();context{let n=numbering("a",counter("milq-figure-note").get().first());[#super(n)#metadata((figure:i,mark:n,body:f.body))<milq-figure-note>]}}
        if graphics{align(center,block(width:4.3in,p.body))}
        if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
          if label!=none{block(width:100%,label)}
          if p.translated!=none{block(p.translated)}
          if p.note!=none{block(p.note)}
        }
      }
      context for item in query(<milq-figure-note>).filter(m=>m.value.figure==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }
    if not art-only{
      if kind==table and p.translated!=none{block(p.translated)}
      p.footnotes
    }

  }
  let official=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
  let classify(e)=if e.func()==heading and e.depth==1{
    let k=lower(number-text(e.body))
    if k in ("materials and methods","material and methods","methods","methodology"){"methods"}
    else if k=="conclusion"{"conclusions"}
    else if official.any(p=>p.first()==k){k}
  }
  let sections(only:false)={
    set par(first-line-indent:(amount:0.5in,all:true))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let groups=(:)
    let cur="preamble"
    for e in nodes{
      let k=classify(e)
      if k!=none{cur=k}
      groups.insert(cur,groups.at(cur,default:())+(e,))
    }
    if groups.at("preamble",default:()).len()>0{capture(groups.at("preamble").join(),only:only)}
    for (k,label) in official{
      let body=groups.at(k,default:())
      let extra=s(k)
      if body.len()>0 or has(extra) or (k=="methods" and (has(safe("ai-disclosure")) or has(safe("ethics")) or has(safe("consent")))){
        if body.len()>0 and classify(body.first())==k{if only{capture(body.join(),only:true)}else{body.first();capture(body.slice(1).join())}}
        else{if not only{heading(numbering:none,label)};capture(body.join(),only:only)}
        if has(extra){capture(extra,only:only)}
        if k=="methods" and not only{method-statements()}
      }
    }
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=("appendix","supplementary").any(k=>has(s(k)))
  let supplement()={
    heading(numbering:none,[Supplementary Material])
    part("appendix",[Appendix]);s("supplementary")
    if mode=="supplement"{refs()}
  }
  if mode=="title"{details()}
  else if mode in ("tables","figures","legends"){
    heading(numbering:none,if mode=="tables"{[Tables]}else if mode=="figures"{[Figures]}else{[Figure Legends]})
    collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:mode=="figures",art-only:false)}
    if mode=="legends"{s("figure-legends")}
  }else if mode=="cover"{title();if named{s("cover-letter")}}
  else if mode=="supplement"{title();supplement()}
  else{
    details()
    pagebreak(weak:true)
    abstract();sections();declarations()
    capture({s("tables");s("figures")},markers:false)
    refs()
    context if query(<milq-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<milq-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true)}
    if has(s("figure-legends")){pagebreak(weak:true);part("figure-legends",[Figure Legends])}
    if mode=="complete"{
      if supplied{pagebreak(weak:true);supplement()}
      if named{part("cover-letter",[Cover Letter])}
    }else{
      if supplied{[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}
