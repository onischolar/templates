#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:1in,header:none)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:18pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:12pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:468pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:468pt,raw(k))).height>.1pt
  let get(k)=meta.at(k,default:"")
  let val(a,k)=a.at(k,default:"")
  let blind=meta.at("is_blind",default:false)
  let people=if blind{()}else{meta.at("authors",default:())}
  let title=get("title")
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let a-name(a)=val(a,"name")
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let en=val(u,"name_en")
    if en in (none,""){val(u,"name")}else{en}
  }).filter(v=>v not in (none,"")).dedup()
  set document(title:if title in (none,""){"APPD Special Projects Proposal"}else{title},author:people.map(a-name).filter(x=>x not in (none,"")))
  let section(h)=block(width:100%,above:18pt,below:12pt,sticky:true,strong(h))
  let fill-section(k,h)={
    section(h)
    if has(k){raw(k);parbreak()}
  }
  let parts=(("background",[Background/Rationale]),("objectives",[Specific Aim(s)/Research Question]),
    ("body",[Research Design and Methods]),("evaluation",[Evaluation]),
    ("significance",[Project Significance]),("budget",[Budget and Budget Narrative]))
  let d=get("program_director_index")
  let dir=if d in (none,""){0}else{int(d)}
  let has-cover=title not in (none,"") or people.len()>0 or get("amount_requested") not in (none,"")
  {
    set par(leading:0pt,spacing:0pt)
    align(center,block(width:100%,above:0pt,below:20pt,sticky:true,{
      text(size:14pt,weight:"bold")[Association of Pediatric Program Directors]
      parbreak();v(6pt);text(size:16pt,weight:"bold")[Special Projects Proposal]
      if title not in (none,""){parbreak();v(12pt);text(size:18pt,weight:"bold",title)}
    }))
    if people.len()>0 {
      section([Investigators])
      for (i,a) in people.enumerate() {
        let name=a-name(a)
        let aff=units(a)
        let email=val(a,"email")
        if name not in (none,""){
          block(width:100%,above:0pt,below:6pt,breakable:false,{
            let role=if i==0{[Principal Investigator]}else{[Co-Investigator]}
            [#role: #strong(name)]
            if i>0 and i+1==dir {[ (Residency or Fellowship Program Director)]}
            if aff.len()>0{linebreak();aff.join("; ")}
            if email not in (none,""){linebreak();email}
          })
        }
      }
      if has("contact-details"){fill-section("contact-details",[Additional Investigator Contact Information])}
    }
    if get("amount_requested") not in (none,""){section([Amount Requested]);get("amount_requested")}
  }
  if has("abstract"){
    if has-cover{pagebreak(weak:true)}
    {
      set par(leading:0pt,spacing:6pt)
      fill-section("abstract",[Abstract])
    }
  }
  if parts.any(p=>has(p.first())) or (not has-cover and not refs and not has("abstract")) {
    if has-cover or has("abstract"){pagebreak(weak:true)}
    for (k,h) in parts{fill-section(k,h)}
  }
  if refs {
    pagebreak(weak:true)
    section([Appendices: Literature Cited])
    render-bib(raw("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)
  }
}
