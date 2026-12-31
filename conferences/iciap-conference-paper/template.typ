#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))= {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let b=meta.is_blind
  let r=meta.at("paper_stage",default:"review")=="review"
  let g(k)=meta.at(k,default:"")
  let supplement=g("output_part")=="supplement"
  let face=("Latin Modern Roman",)+latin-serif
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let au-units(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let afs=authors.map(au-units).flatten().dedup()
  let sn=if g("running_title")!=""{g("running_title")}else{meta.title}
  let sa=if g("running_authors")!="" and not b{g("running_authors")}
    else if b{[Anonymized Author et al.]}else if names.len()>2{[#names.first() et al.]}else{names.join(" and ")}
  let mark=[ICIAP#if g("event_year")!=""{[ #g("event_year")]} Submission]
  let rh=if r{mark}else{sn}
  let la=if r{rh}else{sa}
  let pnum=context str(counter(page).get().first())
  let hdr=context if here().page()>1{
    set text(font:face,size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if calc.odd(here().page()){
      grid(columns:(1fr,26pt),column-gutter:7pt,align:(right,right),rh,pnum)
    }else{grid(columns:(26pt,1fr),column-gutter:7pt,pnum,la)}
  }
  set document(title:meta.title,author:names)
  set page(width:if r{146mm}else{8.5in},height:if r{217mm}else{11in},
    margin:if r{(left:12mm,right:12mm,top:12mm,bottom:12mm)}
      else{(left:47.54mm,right:46.36mm,top:40.86mm,bottom:45.54mm)},
    header:hdr,header-ascent:5.62mm,footer:none,numbering:none)
  set text(font:face,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:15pt,all:false))
  let author-line=for (i,a) in authors.enumerate(){
    if i>0{if i==authors.len()-1{[ and ]}else{[, ]}}
    a.name
    let aff=au-units(a)
    if afs.len()>1 and aff.len()>0{super(aff.map(u=>str(afs.position(x=>x==u)+1)).join(","))}
  }
  let ruler=n=>{
    let ns=str(n)
    let s="0"*calc.max(0,3 - ns.len())+ns
    let t=text(s,size:7pt,font:latin-sans,fill:rgb("#1F7DD9"))
    box(width:13pt,align(right,[#box(width:0pt,move(dx:391.28pt,t))#t]))
  }
  set par.line(numbering:if r{ruler}else{none},number-clearance:17pt,numbering-scope:"document")
  align(center,{
    set par(first-line-indent:0pt,justify:false,leading:2.6pt,spacing:2.6pt)
    text(meta.title,size:14.4pt,weight:"bold")
    v(20pt)
    if b{text([Anonymous #mark],size:10pt)}
    else if names.len()>0{text(author-line,size:10pt)}
    if b{
      v(10pt)
      text([Anonymous Institution],size:9pt)
    }else if afs.len()>0{
      v(11.6pt)
      for (i,a) in afs.enumerate(){
        if i>0{linebreak()}
        text(size:9pt,[#if afs.len()>1{super(str(i+1))}#a])
      }
    }
  })
  v(24pt)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  if not supplement and "abstract" in slots{
    block(inset:(x:10mm),{
      set text(size:9pt)
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
      [#strong([Abstract.]) #slots.abstract]
      if meta.keywords_list.len()>0{block(above:10pt,[#strong([Keywords:]) #meta.keywords_list.join([ · ])])}
    })
  }
  set heading(numbering:(..n)=>if n.pos().len()<=2{numbering("1.1",..n.pos())}else{[]})
  show heading:x=>context{
    let l=x.level
    let n=if l==1{12pt}else{10pt}
    let prefix=if l<=2 and x.numbering!=none{[#numbering(x.numbering,..counter(heading).at(x.location()))#h(1em)]}else{[]}
    let title=if l==4{text(weight:"regular",style:"italic",x.body)}else{strong(x.body)}
    if l>=3{
      // LNCS uses unnumbered run-in headings for levels three and four.
      [#title. ]
    }else{
      block(above:if l==1{10pt}else{7pt},below:if l==1{9pt}else{6pt},sticky:true,{
        set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
        text(size:n,[#prefix#title])
      })
    }
  }
  show ref: it=>{
    if it.element!=none and it.element.func()==heading and it.element.level>=3{link(it.target,it.element.body)}else{it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption:set align(center)
  set figure.caption(separator:[. ])
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  if not supplement{oni-run-in-headings(slots.body,levels:(3,4))}
  let has(x)=x not in (none,"",[],[ ])
  let slot(k)=slots.at(k,default:none)
  let section(t,x)={heading(t,numbering:none);x}
  if not supplement and has(slot("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(depth:1):h=>context block(width:100%,above:10pt,below:9pt,sticky:true,text(size:12pt,weight:"bold",[Appendix #numbering("A",counter(heading).at(h.location()).first()) #h.body]))
    oni-run-in-headings(slot("appendix"),levels:(3,4))
  }
  if not supplement and has(slot("ai-use")){section([Disclosure of Generative AI Use],slot("ai-use"))}
  if not supplement and not b and has(slot("acknowledgements")){section([Acknowledgments],slot("acknowledgements"))}
  if not supplement and not b and has(slot("competing-interests")){block(width:100%,above:8pt,[*Disclosure of Interests.* #slot("competing-interests")])}
  let refs()=if has(slot("bibliography")) or has(slot("bib_manual")){
    heading(numbering:none)[References]
    if has(slot("bibliography")){render-bib(slot("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)}else{slot("bib_manual")}
  }
  if not supplement{refs()}
  if has(slot("supplementary")){
    if g("output_part")=="combined" or supplement{section([Supplementary Material],slot("supplementary"))}
    else{block(width:100%,above:6pt,text(style:"italic")[ICIAP does not accept supplementary material with the paper. Select Combined checking copy to inspect it; export Separate material only for your records.])}
  }
  if supplement{refs()}
}
