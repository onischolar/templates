
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let has(x)=x not in (none,"",[],())
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()} else {meta.at("authors",default:())}
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=authors.map(own).flatten()
  let ids=units.map(u=>u.name).dedup()
  let names=ids.map(k=>{
    let match=units.filter(u=>u.name==k)
    let en=match.find(u=>has(u.at("name_en",default:"")))
    if en==none {match.first().name} else {en.name_en}
  })
  let corr=authors.filter(a=>a.at("corresponding",default:false)==true)
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let lead=15.6pt
  let face=latin-serif
  let at(body,size)=text(font:face,size:size,top-edge:size,bottom-edge:0pt,body)
  set document(title:meta.title,author:authors.map(name))
  set text(font:face,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set page("a4",margin:72pt,footer-descent:10.3pt,footer:context {
    set par(first-line-indent:0pt,justify:false)
    align(center,at(str(counter(page).get().first()),10pt))
  })
  set par(justify:true,first-line-indent:(amount:24pt,all:true),leading:lead,spacing:lead)
  set par.line(numbering:n=>at(str(n),12pt),numbering-scope:"document",number-margin:left,number-clearance:14pt)
  let header(body,level:1)=block(width:100%,above:13.8pt,below:25.1pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    at(if level<=2 {strong(body)} else {strong(emph(body))},12pt)
  })
  set heading(numbering:"1.1.")
  show heading:it=>context {
    let n=if it.numbering==none {[]} else {[#numbering(it.numbering,..counter(heading).at(it.location()))]}
    if n==[] {header(it.body,level:it.level)}
    else {header(grid(columns:(24pt,1fr),n,it.body),level:it.level)}
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(sticky:it.kind == table,width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,at([#strong[#it.supplement #it.counter.display(it.numbering).] #it.body],12pt))
  })
  set table(stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)} else {none},inset:(x:5pt,y:3.5pt))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set par.line(numbering:none)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  v(-1pt)
  block(width:100%,below:29.2pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,at(strong(meta.title),15pt))
  })
  if authors.len()>0 {
    block(width:100%,below:13.8pt,{
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      align(center,at(strong(authors.map(a=>{
        let ns=own(a).map(u=>str(ids.position(i=>i==u.name)+1)).dedup().join(",")
        let star=if corr.contains(a) {if ns in (none, "") {"*"} else {",*"}} else {""}
        [#name(a)#if ns+star!="" {super(ns+star)}]
      }).join(", ")),12pt))
    })
    for (i,a) in names.enumerate() {
      block(width:100%,align(center,at([#super(str(i+1)) #a],12pt)))
    }
    for a in corr {
      let em=a.at("email",default:"")
      let fax=a.at("fax",default:"")
      if has(em) or has(fax) {
        let labels=if has(em) {([E-mail: #email(em)],)} else {()}
        labels+=if has(fax) {([Fax: #fax],)} else {()}
        block(width:100%,align(center,at([#super("*") Corresponding author. #labels.join("; ")],12pt)))
      }
    }
  }
  if "abstract" in slots {
    block(width:100%,above:15.2pt,below:25.1pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      align(center,at(strong[Abstract],12pt))
    })
    slots.abstract
  }
  let kw=meta.at("keywords_list",default:())
  if kw.len()>0 {
    block(width:100%,above:15.2pt,below:13.8pt,{
      set par(first-line-indent:0pt,justify:false)
      [#strong[Keywords:] #kw.join("; ")]
    })
  }
  pagebreak(weak:true)
  slots.body
  if "symbols" in slots {header([Nomenclature]);slots.symbols}
  if not blind and "acknowledgements" in slots {header([Acknowledgements]);slots.acknowledgements}
  if (slots.bibliography not in (none,[])) {
    header([References])
    render-bib(slots.at("bib_manual", default: none), leading: lead, entry-spacing: lead);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:lead,entry-spacing:lead)}
  }
  if "appendix" in slots {
    header([Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    slots.appendix
  }
}
