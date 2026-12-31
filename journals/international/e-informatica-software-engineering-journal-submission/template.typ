#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let first=if au.len()>0{au.first().name.split(" ").last()}else{""}
  let header-author=if au.len()>1{first+" et al."}else{first}
  let roman=("Latin Modern Roman",)+latin-serif
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",footer:context {
    set par(first-line-indent:0pt,justify:false)
    align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display())
    v(3pt)
    line(length:100%,stroke:.4pt)
  },header:context{
    if counter(page).get().first()>1{
      set text(size:9pt)
      set par(justify:false,first-line-indent:0pt)
      [#header-author #h(1fr) e-Informatica Software Engineering Journal]
      v(3pt)
    line(length:100%,stroke:.4pt)
    }
  })
  set text(font:roman,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.55pt,spacing:2.55pt,first-line-indent:(amount:5.8mm,all:true))
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:18pt,below:12pt)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
  set list(marker:[–])
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:6pt,below:6pt,align(center,c))
  let fields=(("abstract-context",[Context:],true),("abstract-gap",[Gap:],false),("abstract-objective",[Objective:],true),("abstract-method",[Method:],true),("abstract-contributions",[Contributions:],true),("abstract-limitations",[Limitations:],false),("abstract-implications",[Implications:],true))
  let structured=fields.any(row=>has(s(row.first())))
  let info()={
    set text(size:9pt)
    set par(justify:false,first-line-indent:0pt,leading:1.95pt,spacing:1.95pt)
    strong([Article info])
    parbreak()
    v(3pt)
    line(length:100%,stroke:.4pt)
    if named and (has(meta.at("replication_package",default:"")) or has(meta.at("tool_url",default:""))){
      strong([Data and code:])
      parbreak()
      if has(meta.at("replication_package",default:"")){[Replication package: #meta.replication_package];parbreak()}
      if has(meta.at("tool_url",default:"")){[Tool development: #meta.tool_url];parbreak()}
    }
    if meta.keywords_list.len()>0{
      strong([Keywords:])
      parbreak()
      for k in meta.keywords_list{k;parbreak()}
    }
  }
  let abstract()={
    set text(size:9pt)
    set par(justify:true,first-line-indent:0pt,leading:1.95pt,spacing:1.95pt)
    if has(s("abstract")) or structured{
      strong([Abstract])
      parbreak()
      v(3pt)
    line(length:100%,stroke:.4pt)
      s("abstract")
      if has(s("abstract")) and structured{parbreak()}
      if structured{
        for (k,t,required) in fields{
          if required or has(s(k)){[#strong(t) #s(k)];parbreak()}
        }
      }
    }
  }
  block(width:100%,below:16pt,align(center,{
    set par(justify:false,first-line-indent:0pt)
    text(size:10pt,weight:"bold",[e-Informatica Software Engineering Journal])
    parbreak()
    v(3pt)
    line(length:100%,stroke:.7pt)
  }))
  block(width:100%,below:20pt,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:3pt)
    text(size:19pt,weight:"bold",hyphenate:false,meta.title)
  }))
  if au.len()>0{
    block(width:100%,below:12pt,align(center,{
      set par(justify:false,first-line-indent:0pt,leading:2.4pt)
      text(size:12pt,au.map(a=>[#a.name#if a.at("corresponding",default:false){super([\*])}]).join(", "))
      for a in au{
        let aff=a.at("affiliation",default:"")
        let mail=a.at("email",default:"")
        let orcid=a.at("orcid",default:"")
        if has(aff) or has(mail) or has(orcid){
          parbreak()
          text(size:9pt,[#a.name: #if has(aff){aff}#if has(mail){[ #mail]}#if has(orcid){[ ORCID: #orcid]}])
        }
      }
    }))
  }
  if has(s("abstract")) or structured or meta.keywords_list.len()>0 or (named and (has(meta.at("replication_package",default:"")) or has(meta.at("tool_url",default:"")))){
    context if oni-exceeds-page(info()+abstract(),columns:1,share:.55){
      info()
      v(8pt)
      abstract()
    }else{
      grid(columns:(34%,1fr),gutter:10pt,align:(left+top,left+top),info(),abstract())
    }
  }
  let anybody=has(s("introduction")) or has(s("body")) or has(s("conclusion")) or has(s("appendix")) or has(s("bibliography"))
  if anybody{
    pagebreak(weak:true)
    if has(s("introduction")){heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
  }
  if named and has(s("acknowledgements")){heading(numbering:none,[Acknowledgment]);s("acknowledgements")}
  if named and (au.len()>1 or has(s("author-contributions"))){
    heading(numbering:none,[CRediT authorship contribution statement])
    s("author-contributions")
  }
  if anybody or has(s("conflict-of-interest")) or has(s("anonymous-conflict-of-interest")){
    heading(numbering:none,[Declaration of competing interest])
    if named and has(s("conflict-of-interest")){s("conflict-of-interest")}
    else if not named and has(s("anonymous-conflict-of-interest")){s("anonymous-conflict-of-interest")}
    else if meta.at("coi_choice",default:"unspecified")=="none"{[The authors declare that they have no known competing financial interests or personal relationships that could have appeared to influence the work reported in this paper.]}
  }
  if has(s("data-availability")){heading(numbering:none,[Data and code availability]);s("data-availability")}
  if named and (anybody or has(s("funding"))){
    heading(numbering:none,[Funding])
    if has(s("funding")){s("funding")}
    else if meta.at("funding_choice",default:"unspecified")=="none"{[This research received no specific funding.]}
  }
  if has(s("ai-declaration")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]);s("ai-declaration")}
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:5.8mm)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>[Appendix #numbering("A.1.",..ns.pos())])
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
}
