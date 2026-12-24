#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:1in,header:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:6pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:2pt,below:2pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:468pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:468pt,raw(k))).height>.1pt
  let clear(v)=if v in (none,""){""}else{v}
  let p(k)=clear(meta.at(k,default:""))
  let blind=meta.at("is_blind",default:false)
  let people=if blind{()}else{meta.at("authors",default:())}
  let field(a,k)=clear(a.at(k,default:""))
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let en=field(u,"name_en")
    if en==""{field(u,"name")}else{en}
  }).filter(v=>v!="").dedup()
  let title=p("title")
  set document(title:title,author:people.map(a=>field(a,"name")).filter(v=>v!=""))
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let head(h)=block(width:100%,above:7pt,below:4pt,sticky:true,strong(h))
  let field-block(k,h)={
    head(h)
    if has(k){raw(k);parbreak()}
  }
  let sections=(("body",[Equipment and Capabilities]),("need",[Need and Research Relevance]),("projects",[Research Projects and Programs]),("collaboration",[Multi-Institutional Collaboration and Shared Use]),("impact",[Broader Impacts]),("sustainability",[Sustainability, Management, and Maintenance]))
  let cover=title!="" or people.len()>0 or has("abstract") or p("budget_request")!="" or (not blind and has("institutions"))
  let narrative=sections.any(x=>has(x.first()))
  let budgets=has("budget") or has("budget-justification")
  if title!=""{
    block(width:100%,above:0pt,below:11pt,sticky:true,strong(title))
  } else {
    block(width:100%,above:0pt,below:11pt,sticky:true,strong[Research Equipment Grant Proposal])
  }
  if not blind and has("institutions"){field-block("institutions",[Lead and Partner Institutions])}
  if people.len()>0{
    head([Principal Investigators])
    for (i,a) in people.enumerate(){
      let name=field(a,"name")
      if name!=""{
        let role=if i==0{[Lead PI]}else{[PI / Co-PI]}
      let email=field(a,"email")
        let affs=units(a)
        block(above:0pt,below:0pt,breakable:false,{
          [#role: #strong(name)]
          if affs.len()>0{[; #affs.join("; ")]}
          if email!=""{[; #email]}
        })
      }
    }
  }
  field-block("abstract",[Abstract])
  if p("budget_request")!=""{head([Total Budget Request]);p("budget_request");parbreak()}
  if narrative or (not cover and not refs and not budgets){
    if cover{pagebreak(weak:true)}
    head([Project Description])
    for (k,h) in sections{
      field-block(k,h)
    }
  }
  if refs{
    pagebreak(weak:true)
    head([References])
    render-bib(raw("bibliography"),size:12pt,leading:2pt,entry-spacing:6pt)
  }
  if budgets{
    pagebreak(weak:true)
    head([Budget and Cost-Share Details])
    if has("budget"){field-block("budget",[Budget Table])}
    if has("budget-justification"){field-block("budget-justification",[Budget Justification])}
  }
  for (k,h) in (("cv",[Biographical Sketches]),("collaboration-letters",[Letters of Collaboration or Commitment]),("support",[CRO Memo of Support]),("quote",[Appendices: Itemized Quotes])){
    if not blind and has(k){pagebreak(weak:true);field-block(k,h)}
  }
}
