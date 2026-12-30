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
  let mode=m("document_mode",d:"main")
  let lead=8.7pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let section-number(..nums)=if nums.pos().len()==1{numbering("1.",..nums.pos())}else{numbering("1.1",..nums.pos())}
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<bprog-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<bprog-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name)}
    field([Correspondence address],m("correspondence_address"))

  }
  let details()={title();signatures();field([Word count],m("word_count"))}
  let abstract()={
    let pairs=(("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))) or has(m("trial_registration")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{if m("article_type",d:"review")=="review"{if has(s(k)){s(k);parbreak()}}else{field(l,s(k))}}
      field([Trial registration],m("trial_registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let method-statements()={
    if has(safe("ethics")){field([Ethical approval],safe("ethics"))}
    if has(safe("consent")){field([Informed consent],safe("consent"))}
  }
  let declarations()={
    if named{part("author-contributions",[CRediT authorship contribution statement])}
    if has(safe("funding")){heading(numbering:none,[Funding]);safe("funding");parbreak()}
    if has(safe("conflict-of-interest")){heading(numbering:none,[Declaration of competing interests]);safe("conflict-of-interest");parbreak()}
    if has(safe("data-availability")){heading(numbering:none,[Data availability statement]);safe("data-availability");parbreak()}
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]);safe("ai-disclosure");parbreak()}
    if named{part("acknowledgements",[Acknowledgements])}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<bprog-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[follows in the tables section.]}else{[supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<bprog-art> #if not only and markers{[Unnumbered table follows in the tables section.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bprog-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<bprog-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("bprog-note").update(0)
      {
        show footnote:f=>{counter("bprog-note").step();context{let n=numbering("a",counter("bprog-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<bprog-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<bprog-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let sections(only:false)={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let targets=(("practice-points",[Practice Points]),("research-agenda",[Research Agenda]),("summary",[Summary]))
    let key(e)=if e.func()==heading and e.depth==1{let n=lower(number-text(e.body));if n=="practice points"{"practice-points"}else if n=="research agenda"{"research-agenda"}else if n=="summary"{"summary"}}
    let cuts=range(nodes.len()).filter(i=>key(nodes.at(i))!=none)
    let ends=cuts.map(i=>range(i+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).depth==1)).map(i=>if i==none{nodes.len()}else{i})
    let moved=range(nodes.len()).filter(i=>range(cuts.len()).any(j=>i >= cuts.at(j) and i < ends.at(j)))
    let body=nodes.enumerate().filter(p=>p.first() not in moved).map(p=>p.last())
    let methods=body.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    if methods!=none and not only{
      let end=range(methods+1,body.len()).find(i=>body.at(i).func()==heading and body.at(i).depth==1)
      let end=if end==none{body.len()}else{end}
      capture(body.slice(0,end).join());method-statements();capture(body.slice(end).join())
    }else{capture(body.join(),only:only);if not only{method-statements()}}

    for (k,label) in targets{
      let matching=range(cuts.len()).filter(j=>key(nodes.at(cuts.at(j)))==k)
      if matching.len()>0 or has(s(k)){
        if not only{if matching.len()>0{nodes.at(cuts.at(matching.first()))}else{heading(numbering:none,label)}}
        for j in matching{capture(nodes.slice(cuts.at(j)+1,ends.at(j)).join(),only:only)}
        if has(s(k)){capture(s(k),only:only)}
      }
    }
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=has(s("supplementary"))
  let supplement()={
    set heading(numbering:none)
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary material]);s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):e=>block(sticky:true,strong([Appendix #letter#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,end).join()
      }
    }
    parbreak()
  }
  let graphical()={
    set figure(numbering:none)
    show figure.where(kind:image):set figure(numbering:none,supplement:none)
    s("graphical-abstract")
  }
  if mode in ("tables","figures"){
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:true,art-only:true)}
  }else if mode=="highlights"{heading(numbering:none,[Highlights]);s("highlights")}
  else if mode=="graphical-abstract"{set page(width:13cm,height:auto,margin:0pt,numbering:none);graphical()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter])}}
  else if mode=="title"{details()}
  else if mode=="supplement"{title();supplement()}
  else{
    if mode=="complete" {details();pagebreak(weak:true);title()}
    else {details()}
    field([Article type],if m("article_type",d:"review")=="review"{[Review]}else if m("article_type")=="original"{[Original research]}else{[Systematic review]});abstract();sections();capture({s("tables");s("figures")},markers:false);if named{part("collaborators",[Collaborators])};appendix();declarations()
    refs()
    context if query(<bprog-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<bprog-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends");parbreak()}
    if mode=="complete"{
      context if query(<bprog-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
      if supplied{pagebreak(weak:true);supplement()}
      part("highlights",[Highlights]);if has(s("graphical-abstract")){heading(numbering:none,[Graphical abstract]);graphical()};if named{part("cover-letter",[Cover letter])}
    }else{
      if supplied{[Supplementary material is supplied separately.];parbreak()}
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()};if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()};if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}
