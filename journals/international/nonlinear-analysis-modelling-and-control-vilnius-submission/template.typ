#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let marks(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
  let short=if named and has(g("short_author")){g("short_author")}else if named{authors.map(a=>a.name).join(", ")}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:22.5mm,top:37mm,bottom:41mm),header:context{
    let p=counter(page).get().first()
    set text(size:9pt)
    if p==1{grid(columns:(1fr,auto),align:(left,right),[Nonlinear Analysis: Modelling and Control],[Author's version])}
    else if calc.even(p){grid(columns:(auto,1fr),align:(left,right),str(p),short)}
    else{grid(columns:(1fr,auto),align:(left,right),if has(g("short_title")){g("short_title")}else{meta.title},str(p))}
  },footer:context{
    if counter(page).get().first()>1{align(if calc.even(counter(page).get().first()){right}else{left},text(size:9pt,"https://www.journals.vu.lt/nonlinear-analysis"))}
  },header-ascent:25%,footer-descent:30%)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.6pt,spacing:2pt,justify:true,first-line-indent:(amount:11pt,all:false))
  set par.line(numbering:if g("line_numbers",d:true){n=>text(size:6pt,str(n))}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set block(above:18pt,below:8pt,sticky:true)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first()),n),number-align:right)
  show math.equation.where(block:true):set align(left)
  show heading.where(level:1):it=>{counter(math.equation).update(0);it}
  set figure.caption(separator:[. ])
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show footnote.entry:set text(size:9pt)
  show raw.where(block:true):set text(size:10pt)
  show figure.where(kind:"algorithm"):set text(font:mono-stack,size:10pt)
  let statement(k,label,private:false)=if has(s(k)) and (not private or named){
    block(above:7pt,below:4pt,{set par(first-line-indent:0pt);[#strong(label). #s(k)]})
  }
  show regex("[!-~]{48,}"): r=>r.text.clusters().chunks(9).map(t=>t.join("")).join(sym.zws)
  block(above:70pt,below:12pt,sticky:true,{set par(first-line-indent:0pt,justify:false,leading:4pt);text(size:14pt,weight:"bold")[#meta.title#if named and (has(s("title-note")) or has(s("funding"))){footnote(numbering:"*",{if has(s("title-note")){s("title-note");parbreak()};if has(s("funding")){s("funding")}})}]})
  if authors.len()>0{
    block(below:14pt,text(weight:"bold",authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", ")))
    for (i,u) in units.enumerate(){
      block(above:3pt,text(size:10pt)[#super(numbering("a",i+1))#h(3pt)#u])
    }
    for a in authors{
      let address=a.at("address",default:"")
      let email=a.at("email",default:"")
      let note=a.at("note",default:"")
      let current=a.at("present_address",default:"")
      let orcid=a.at("orcid",default:"")
      if (address,email,note,current,orcid).any(has){
        block(above:2pt,{set par(first-line-indent:0pt,leading:2pt);text(size:9pt)[#a.name#if has(address){[; #address]}#if has(email){[; #link("mailto:"+email,email)]}#if has(orcid){[; ORCID: #orcid]}#if has(current){[; Present address: #current]}#if has(note){[; #note]}]})
      }
    }
    for k in ("author-note","author-notes","author-contact","present-address"){if has(s(k)){s(k);parbreak()}}
  }
  if has(g("submission_date")){block(above:8pt,text(size:9pt)[#strong[Submitted:] #g("submission_date")])}
  if has(s("abstract")){
    block(above:12pt,below:8pt,{set par(first-line-indent:0pt,leading:3pt);text(size:10pt)[#strong[Abstract.] #s("abstract")]})
  }
  if meta.keywords_list.len()>0{
    block(below:4pt,text(size:9pt)[#strong[Keywords:] #meta.keywords_list.join("; ").])
  }
  if has(g("msc")){block(below:8pt,text(size:9pt)[#strong[AMS Subject Classification:] #g("msc")])}
  counter(footnote).update(0)
  s("body")
  statement("acknowledgements",[Acknowledgment],private:true)
  statement("author-contributions",[Author contributions],private:true)
  if named{statement("competing-interests",[Conflicts of interest])}else{statement("competing-interests-blind",[Conflicts of interest])}
  if named{statement("data-availability",[Data availability])}else{statement("data-availability-blind",[Data availability])}
  if named{statement("ethics",[Ethics approval and consent])}else{statement("ethics-blind",[Ethics approval and consent])}
  statement("ai-declaration",[AI use])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:5pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context {
      let n=counter(heading).at(h.location()).first()
      block(above:18pt,below:8pt,sticky:true,strong([Appendix #numbering("A",n). #h.body]))
    }
    set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first()),n))
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    for e in nodes{if e.func()==heading and e.depth==1{counter(math.equation).update(0)};e}
  }
}
