#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let a=if meta.is_blind{()}else{meta.authors}
  let named=not meta.is_blind
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_part",default:"main")
  let bsl=g("journal")!="jsl"
  let roman=("Latin Modern Roman","New Computer Modern")+latin-serif
  let sans=("Latin Modern Sans","New Computer Modern Sans")+latin-sans
  let units(u)=u.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.name}).filter(has).dedup()
  let full-sup=(s("supplementary"),s("supplement")).filter(has).join([#parbreak()])
  let surnames=if has(g("short_author")){g("short_author")}else if a.len()==1{a.first().name}else if a.len()>1{a.first().name+" et al."}else{""}
  let header=context{
    let p=counter(page).get().first()
    if p>1{
      set text(size:7pt)
      if calc.even(p){grid(columns:(auto,1fr),align:(left,center),str(p),upper(if named{surnames}else{""}))}
      else{grid(columns:(1fr,auto),align:(center,right),upper(if has(g("short_title")){g("short_title")}else{meta.title}),str(p))}
    }
  }
  set document(title:meta.title,author:a.map(u=>u.name))
  set page(paper:"us-letter",margin:(x:132.7pt,top:118pt,bottom:100pt),header:header,header-ascent:10%)
  set text(font:roman,size:if bsl{11pt}else{10pt},lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:0pt,first-line-indent:(amount:1em,all:false))
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:6pt,below:2pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:1.5pt,spacing:0pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(stroke:(x,y)=>if y==0{(top:.6pt,bottom:.4pt)}else{none},inset:(x:3pt,y:3pt))
  set math.equation(numbering:"(1)",number-align:left+horizon)
  let part(k,label)=if has(s(k)){
    block(above:12pt,below:6pt,sticky:true,text(font:sans,size:9pt,weight:"bold",label))
    text(size:9pt,s(k));parbreak()
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    align(center,block(above:12pt,below:8pt,text(size:if bsl{8pt}else{7pt})[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:if bsl{9pt}else{8pt},leading:2pt,entry-spacing:0pt)}else{s("bib_manual")}
  }

  let front()={
    align(center,block(width:100%,above:30pt,below:29pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt)
      text(size:10pt,upper(meta.title))
    }))
    if a.len()>0{
      align(center,block(width:100%,below:28pt,{
        set par(justify:false,first-line-indent:0pt)
        text(size:7pt,upper(a.map(u=>u.name).join(", ",last:" and ")))
      }))
      if has(s("author-note")){footnote(numbering:n=>"",s("author-note"))}
    }
    counter(footnote).update(0)
    if has(s("abstract")){block(inset:(x:18pt),above:4pt,below:12pt,{
      set text(size:if bsl{8pt}else{7pt})
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      [#strong[Abstract.] #s("abstract")]
    })}
    if has(g("msc_primary")) or has(g("msc_secondary")){
      footnote(numbering:n=>"",[MSC2020: #if has(g("msc_primary")){[Primary #g("msc_primary")]}#if has(g("msc_secondary")){[; secondary #g("msc_secondary")]}])
    }
    if meta.keywords_list.len()>0{footnote(numbering:n=>"",[Keywords: #meta.keywords_list.join(", ").])}
    if has(g("ccs")){footnote(numbering:n=>"",[ACM CCS: #g("ccs")])}
    counter(footnote).update(0)
  }
  let addresses()=if named{
    for u in a{
      let info=units(u)
      block(above:10pt,below:3pt,{
        set text(size:7pt)
        set par(first-line-indent:11pt,leading:2pt,spacing:1pt)
        text(upper(u.name))
        for x in info{parbreak();upper(x)}
        let addr=u.at("address",default:"")
        if has(addr) and addr not in info{parbreak();upper(addr)}
        for (k,label) in (("present_address","Current address"),("email","E-mail"),("orcid","ORCID"),("note","Author note")){
          let v=u.at(k,default:"")
          if has(v){parbreak();[#emph(label): #v]}
        }
        if u.at("corresponding",default:false){parbreak();[Corresponding author]}
      })
    }
    part("present-address","Current address")
  }
  if mode=="supplement"{
    align(center,block(width:100%,below:12pt,text(font:sans,size:17.3pt,weight:"bold",[Supplementary Material])))
    align(center,strong(meta.title))
    if a.len()>0{align(center,a.map(u=>u.name).join(", ",last:" and "));parbreak()}
    if has(full-sup){full-sup}
    refs()
    return
  }
  front()
  let run-in(body)=if has(body){
    let pending=()
    let markers=()
    let flush(pending,markers)={
      for h in pending{
        block(width:100%,height:0pt,above:0pt,below:0pt,sticky:true,{show heading: _=>[];h})
        context{
          let nums=counter(heading).get()
          let mark=if h.at("numbering",default:"1.1")==none{""}else{numbering("1.1",..nums)}
          text(size:if bsl{11pt}else{10pt},weight:if h.at("depth",default:1)==3{"regular"}else{"bold"},style:if h.depth==3{"italic"}else{"normal"},[#if mark!=""{[#if h.depth==1{[§]}#mark. ]}#h.body. ])
        }
      }
      for marker in markers{marker}
    }
    for n in body.at("children",default:(body,)){
      if n.func()==heading{pending.push(n)}
      else if pending.len()>0 and n.func() in (parbreak,[ ].func()){}
      else if pending.len()>0 and n.func() in ((context none).func(),metadata){markers.push(n)}
      else{
        if pending.len()>0{flush(pending,markers);pending=();markers=()}
        n
      }
    }
    if pending.len()>0{flush(pending,markers)}
  }
  run-in(s("body"))
  if has(s("appendix")){
    counter(heading).update(0)
    let an(..n)={
      let ns=n.pos()
      if ns.len()==1{numbering("A",ns.first())}else{numbering("A.1",..ns)}
    }
    set heading(numbering:an,supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,above:14pt,below:6pt,sticky:true,[Appendix #numbering("A",counter(heading).get().first()). #h.body])
    if not s("appendix").fields().at("children",default:(s("appendix"),)).any(x=>x.func()==heading and x.depth==1){heading[Appendix]}
    s("appendix")
  }
  if named{
    part("acknowledgements","Acknowledgments")
    part("funding","Funding")
    part("author-contributions","Author Contributions")
    part("competing-interests","Competing Interests")
  }
  let ai=if named{"ai-disclosure"}else{"ai-disclosure-blind"}
  if not named{part("competing-interests-blind","Competing Interests")}
  part(ai,"Statement on AI use")
  if has(s("supplementary-material")) or has(full-sup){
    block(above:12pt,below:6pt,sticky:true,text(font:sans,size:9pt,weight:"bold")[Supplementary Material])
    if has(s("supplementary-material")){text(size:9pt,s("supplementary-material"));parbreak()}
    if has(full-sup){if mode=="complete"{full-sup}else{[Supplementary material is supplied separately.]}}
  }
  refs()
  addresses()
}
