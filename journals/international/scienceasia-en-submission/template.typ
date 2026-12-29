
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let get(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let en(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(own).flatten()
  let keys=units.map(u=>u.name).dedup()
  let places=keys.map(k=>{
    let matching=units.filter(u=>u.name==k)
    let preferred=matching.find(u=>has(u.at("name_en",default:"")))
    if preferred==none {matching.first().name} else {preferred.name_en}
  })
  let corr=aa.filter(a=>a.at("corresponding",default:false)==true)
  let emails=corr.map(a=>a.at("email",default:"")).filter(has).dedup()
  let address(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let deco=latin-serif
  let lead=8.7pt
  let at(s,p)=text(font:deco,size:p,top-edge:p,bottom-edge:0pt,s)
  set document(title:meta.title,author:aa.map(en))
  set page("a4",margin:(x:70.9pt,y:72pt))
  set text(font:deco,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:false,first-line-indent:(amount:31.2pt,all:false),leading:lead,spacing:lead)
  set par.line(numbering:n=>at(str(n),10pt),numbering-scope:"document",number-margin:left,number-clearance:14.15pt)
  let h1(body,level:1)=block(width:100%,above:10.35pt,below:8.7pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    at(if level==1 {strong(upper(body))} else if level==2 {strong(body)} else {strong(emph(body))},12pt)
  })
  set heading(numbering:none)
  show heading:it=>h1(it.body,level:it.level)
  set math.equation(numbering:"(1)",number-align:right)
  let supplemental=state("scienceasia-supplementary",false)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(sticky:it.kind == table,width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    at([#strong[#it.supplement #it.counter.display(it.numbering).] #it.body],12pt)
  })
  show ref:it=>context {
    let e=it.element
    if e!=none and e.func()==figure and e.kind in (image,table) and supplemental.at(e.location()) {
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let label=if e.kind==image {[Figure]} else {[Table]}
      let pref=if it.supplement==auto {label} else {it.supplement}
      link(e.location(),[#pref #numbering("S1",n)])
    } else {it}
  }
  set table(stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)} else {none},inset:(x:5pt,y:3pt))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set par.line(numbering:none)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  v(-.9pt)
  block(width:100%,below:10.35pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    at(strong(meta.title),14pt)
  })
  if aa.len()>0 {
    block(width:100%,below:8.7pt,{
      set par(first-line-indent:0pt,justify:false)
      strong(aa.map(a=>{
        let mark=own(a).map(u=>numbering("a",keys.position(k=>k==u.name)+1)).dedup().join(",")
        [#en(a)#if mark not in (none, "") or corr.contains(a) {super(mark+if corr.contains(a) {if mark in (none, "") {"*"} else {",*"}} else {""})}]
      }).join(", "))
    })
    for (i,u) in places.enumerate() {
      block(width:100%,{
        set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
        [#super(numbering("a",i+1)) #u]
      })
    }
    if emails.len()>0 {
      block(width:100%,below:8.7pt)[#super("*") Corresponding author, e-mail: #emails.map(address).join("; ")]
    }
  }
  if "abstract" in slots {
    block(width:100%,above:10.35pt,{
      set par(first-line-indent:0pt,justify:false)
      [#strong[ABSTRACT]: #slots.abstract]
    })
  }
  let kw=meta.at("keywords_list",default:())
  if kw.len()>0 {
    block(width:100%,above:10.35pt,below:10.35pt,{
      set par(first-line-indent:0pt,justify:false)
      [#strong[KEYWORDS]: #kw.join(", ")]
    })
  }
  slots.body
  if "appendix" in slots {
    block(width:100%,above:10.35pt,below:8.7pt,sticky:true,strong[Appendix A. Supplementary data])
    supplemental.update(true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1",supplement:[Figure])
    show figure.where(kind:table):set figure(numbering:"S1")
    slots.appendix
    supplemental.update(false)
  }
  if not blind and "acknowledgements" in slots {
    block(width:100%,above:10.35pt,[#emph[Acknowledgements]: #slots.acknowledgements])
  }
  let funding=get("funding_statement")
  if not blind and has(funding) {block(width:100%,if "acknowledgements" not in slots {[#emph[Acknowledgements]: #funding]} else {funding})}
  let coi=get("competing_interests")
  if not blind and has(coi) {h1([Conflict of Interest]);block(width:100%,coi)}
  let contributions=get("author_contributions")
  if not blind and has(contributions) {h1([Author Contributions]);block(width:100%,contributions)}
  if slots.at("bibliography",default:none) not in (none,[]) {
    h1([References])
    { {set par(first-line-indent:0pt,leading:lead,spacing:lead);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:lead,entry-spacing:lead)}}
  }
}
