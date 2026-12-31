#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:481.95pt,height:680.4pt,margin:56.7pt)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:1.55pt,spacing:3pt,first-line-indent:(amount:14.2pt,all:false))
  set list(marker:[–])
  let special(h)=h.level==1 and lower(number-text(h.body)) in ("introduction","conclusion","conclusions","references","appendix")
  let chapter-numbers(h)={
    let n=query(selector(heading.where(level:1)).before(h.location(),inclusive:true)).filter(k=>k.numbering=="1.1." and not special(k)).len()
    if h.numbering==none or special(h) or n==0{none}
    else{(n,)+counter(heading).at(h.location()).slice(1,calc.min(h.level,counter(heading).at(h.location()).len()))}
  }
  set heading(numbering:"1.1.")
  show heading: h=>context{
    let nums=if h.numbering=="1.1."{chapter-numbers(h)}else{none}
    let label=if nums!=none{[#numbering("1.1.",..nums) #h.body]}
      else if h.numbering not in (none,"1.1."){[#numbering(h.numbering,..counter(heading).at(h.location()).slice(0,h.level)) #h.body]}
      else{h.body}
    let sz=(11pt,10.5pt,9.5pt).at(calc.min(2,h.level - 1))
    block(width:100%,above:12pt,below:6pt,sticky:true,{
      set text(size:sz,weight:"bold")
      set par(first-line-indent:0pt,justify:false)
      label
    })
  }
  show ref: it=>context{
    let h=it.element
    if h!=none and h.func()==heading and h.numbering=="1.1."{
      let ns=chapter-numbers(h)
      link(it.target,if ns==none{h.body}else{[Section #numbering("1.1",..ns)]})
    }else{it}
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,text(size:9pt,[
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}#it.body
  ])))
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.4pt,spacing:4pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.3pt,spacing:3pt)
  let title()=block(width:100%,below:12pt,sticky:true,align(center,text(size:12pt,weight:"bold",upper(meta.title))))
  let authors()=if named and people.len()>0{
    let aff(a)=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(has).dedup()
    let afs=people.map(aff).flatten().dedup()
    block(width:100%,above:12pt,below:6pt,align(center,text(size:11pt,people.map(a=>{
      let marks=aff(a).map(k=>str(afs.position(v=>v==k)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}#if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}]
    }).join([, ]))))
    for (i,a) in afs.enumerate(){block(width:100%,align(center,text(size:9.5pt,style:"italic",[#super(str(i+1)) #a])))}
    for a in people{
      let mail=a.at("email",default:"")
      let iscorr=a.at("corresponding",default:false)
      let addr=a.at("address",default:"")
      if has(mail) or has(addr) or iscorr{
        block(width:100%,align(center,text(size:9.5pt,style:"italic",[
          #if iscorr{[Corresponding author: ]}#a.name#if has(mail){[, #link("mailto:"+mail,mail)]}#if has(addr){[, #addr]}
        ])))
      }
    }
    if has(g("correspondence_address")){block(width:100%,align(center,text(size:9.5pt,style:"italic",g("correspondence_address"))))}
  }
  let parts=(("abstract-purpose","Purpose"),("abstract-methods","Research methodology"),("abstract-findings","Findings"),("abstract-research-limitations","Research limitations"),("abstract-practical-implications","Practical implications"),("abstract-originality","Originality/Value"))
  let front()={
    let item(x)=block(width:100%,above:3pt,below:0pt,inset:(x:14.2pt),{
      set text(size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:1.35pt,spacing:3pt)
      x
    })
    if present("abstract") or parts.any(pair=>present(pair.first())){
      if present("abstract"){item([*Abstract.* #s("abstract")])}
      else{item([*Abstract.*])}
      for (k,lab) in parts{
        if present(k){item([#emph(lab) – #s(k)])}
      }
    }
    if meta.keywords_list.len()>0{item([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let field(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let private()=if named{
    field([Acknowledgements],"acknowledgements")
    field([Funding],"funding")
    field([Author contributions],"author-contributions")
    heading(numbering:none)[Disclosure statement]
    if present("competing-interests"){s("competing-interests")}
    else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
    field([Current affiliation],"author-note")
    field([AI declaration],"ai-declaration")
    field([Data availability],"data-availability")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:2pt,hanging-indent:21.25pt)}
    else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    set heading(numbering:none)
    s("appendix")
  }
  if mode=="title" or mode=="complete"{
    title();authors();front();private()
    if mode=="complete"{pagebreak(weak:true)}
  }
  if mode=="supplement"{
    title()
    if named{authors()}
    field([Supplementary material],"supplement")
  }else if mode!="title"{
    title()
    if mode=="manuscript"{authors()}
    front()
    s("body");s("figures");s("tables")
    if mode=="manuscript"{private()}
    refs();appendix()
    if mode=="complete"{field([Supplementary material],"supplement")}
    else if present("supplement"){block([Supplementary material is provided in the separate supplementary-material export.])}
  }
}
