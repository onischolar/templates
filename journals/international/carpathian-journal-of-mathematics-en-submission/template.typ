#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k)=meta.at(k,default:"")
  let filled(v)=v not in (none,"",[])
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let name(a)=if filled(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(x=>filled(x.name))
  let all=aa.map(own).flatten()
  let keys=all.map(x=>x.name).dedup()
  let unit(k)={
    let row=all.find(x=>x.name==k and filled(x.at("name_en",default:"")))
    if row==none {k} else {row.name_en}
  }
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let face=latin-serif.at(3)
  let tx(body,s)=text(font:face,size:s,top-edge:s,bottom-edge:0pt,body)
  let msc=get("msc_2020")
  let kw=meta.at("keywords_list",default:())
  let lead=2pt
  set document(title:meta.title,author:aa.map(name))
  set text(font:face,size:9.96pt,top-edge:9.96pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:11.96pt,all:true))
  set page(width:174mm,height:249mm,binding:left,
    margin:(inside:20mm,outside:16mm,top:53.86pt,bottom:53.86pt),header-ascent:5.98pt,
    header:context {
      let p=counter(page).get().first()
      let width=138mm
      let header(s)=tx(s,6.97pt)
      let visual(v)=measure(header(v)).width < width - 32pt
      set par(justify:false,first-line-indent:0pt)
      if p==1 {move(dy:-4.89pt,tx(strong[CARPATHIAN J. MATH.],9.96pt))}
      else if calc.even(p) {
        let auth=if blind {""} else {get("running_authors")}
        grid(columns:(16pt,1fr,16pt),header(str(p)),align(center,if visual(auth) {header(auth)}),[])
      } else {
        let label=if filled(get("running_title")) {get("running_title")} else {meta.title}
        grid(columns:(16pt,1fr,16pt),[],align(center,if visual(label) {header(label)}),align(right,header(str(p))))
      }
    })
  let main-head(body)=block(width:100%,above:15pt,below:7.97pt,sticky:true,
    align(center,tx(smallcaps(body),9.96pt)))
  set heading(numbering:"1.1.")
  show heading:it=>context {
    let n=counter(heading).at(it.location())
    let tag=if it.numbering==none {""} else {numbering(it.numbering,..n)}
    if it.level==1 {main-head([#tag #it.body])}
    else {block(width:100%,sticky:true,above:7.97pt,below:2pt,tx(strong([#tag #it.body.]),9.96pt))}
  }
  let secnum(n) = {
    let h=counter(heading).get()
    [#if h.len()>0{h.first()}else{0}.#n]
  }
  show figure.where(kind:"theorem"):set figure(numbering:secnum)
  show figure.where(kind:"lemma"):set figure(numbering:secnum)
  show figure.where(kind:"corollary"):set figure(numbering:secnum)
  show figure.where(kind:"proposition"):set figure(numbering:secnum)
  show figure.where(kind:"definition"):set figure(numbering:secnum)
  show figure.where(kind:"example"):set figure(numbering:secnum)
  show figure.where(kind:"remark"):set figure(numbering:secnum)
  set math.equation(numbering:n=>[(#secnum(n))],number-align:right)
  show math.equation.where(block:true):set block(above:7pt,below:7pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>align(center,tx([#smallcaps[#it.supplement #it.counter.display(it.numbering).] #it.body],7.97pt))
  set table(stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}),inset:3pt)
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set footnote.entry(separator:line(length:59.78pt,stroke:.4pt))
  show footnote.entry:set text(size:7.97pt,top-edge:7.97pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  v(38.84pt)
  block(width:100%,below:24.5pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:3.6pt,spacing:3.6pt)
    tx(strong(meta.title),14.35pt)
  })
  if aa.len()>0 {
    block(width:100%,below:20.72pt,{
      set par(first-line-indent:0pt,justify:false)
      aa.map(a=>{
        let tags=own(a).map(x=>x.name).dedup().map(k=>str(keys.position(q=>q==k)+1)).join(",")
        [#smallcaps(name(a))#if tags!="" {super(tags)}]
      }).join(", ",last:" and ")
    })
  }
  if filled(msc) or kw.len()>0 or aa.any(a=>a.at("corresponding",default:false)==true and filled(a.at("email",default:""))) {
    show footnote:it=>hide(it)
    footnote(block(width:100%,inset:(left:11.96pt),{
      set par(first-line-indent:0pt)
      if filled(msc) {block[2020 Mathematics Subject Classification. #msc.]}
      if kw.len()>0 {block[#emph[Key words and phrases.] #kw.join(", ").]}
      for a in aa.filter(a=>a.at("corresponding",default:false)==true and filled(a.at("email",default:""))) {
        block[Corresponding author: #name(a); e-mail address: #mail(a.email).]
      }
    }))
  }
  if "abstract" in slots {
    block(width:100%,below:11.3pt,{
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
      set text(size:7.97pt,top-edge:7.97pt)
      [#tx(smallcaps[Abstract.],9.96pt) #slots.abstract]
    })
  }
  slots.body
  if not blind and "acknowledgements" in slots {main-head([Acknowledgements]);slots.acknowledgements}
  if "appendix" in slots {main-head([Appendix]);slots.appendix}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    main-head([References])
    set text(size:7.97pt,top-edge:7.97pt,bottom-edge:0pt)
    ({render-bib(slots.at("bib_manual", default: none), leading:2pt, entry-spacing:2pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:2pt,entry-spacing:2pt)}})
  }
  if aa.len()>0 {
    block(width:100%,above:9.96pt,{
      set text(size:7.97pt,top-edge:7.97pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      for (i,k) in keys.enumerate() {block[#super(str(i+1)) #smallcaps(unit(k))]}
      for a in aa.filter(a=>filled(a.at("email",default:""))) {
        block[#emph[Email address:] #mail(a.email)]
      }
    })
  }
}
