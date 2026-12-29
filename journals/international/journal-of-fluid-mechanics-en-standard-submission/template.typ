#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k, default:"")
  let has(x)=x not in (none,"",[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let affiliations(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(affiliations).flatten()
  let keys=units.map(u=>u.name).dedup()
  let unit(k)={
    let matches=units.filter(u=>u.name==k)
    let eng=matches.find(u=>has(u.at("name_en",default:"")))
    if eng==none {k} else {eng.name_en}
  }
  let mails=aa.filter(a=>a.at("corresponding",default:false)==true).map(a=>a.at("email",default:"")).filter(has).dedup()
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let serif=latin-serif.at(1)
  let size=10.7pt
  let at(body,n:size)=text(font:serif,size:n,top-edge:n,bottom-edge:0pt,body)
  let double=get("review_spacing")=="referee"
  let lead=if double {13.21pt} else {1.25pt}
  let width=382.56pt
  let short-t=if has(get("running_title")) {get("running_title")} else {meta.title}
  let short-a=if blind {""} else if has(get("running_authors")) {get("running_authors")} else {aa.map(name).join(", ")}
  set document(title:meta.title,author:aa.map(name))
  set page(width:174mm,height:247mm,margin:(top:54.67pt,bottom:47.75pt,inside:47.99pt,outside:174mm - 47.99pt - width),
    header-ascent:5.98pt,footer-descent:17.92pt,
    header:context {
      set par.line(numbering:none)
      let n=counter(page).get().first()
      let s=if calc.even(n) { short-a } else { short-t }
      if n>1 and has(s) and measure(at(s),width:width).height <= size {
        align(center,emph(at(s)))
      }
    },
    footer:context {
      set par.line(numbering:none)
      let n=counter(page).get().first()
      if n>1 {align(if calc.odd(n) {right} else {left},at(str(n),n:10.2pt))}
    })
  set text(font:serif,size:size,top-edge:size,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:10pt,leading:lead,spacing:lead)
  set par.line(numbering:n=>at(str(n),n:7.97pt),numbering-scope:"document",number-margin:left,number-clearance:9.97pt)
  show table:set par.line(numbering:none)
  show table:set text(size:8.7pt,top-edge:8.7pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  set table(stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)} else {none},inset:(x:4pt,y:3pt))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  let appendix=state("jfm-appendix",false)
  let eq-label(loc,n)=numbering(if appendix.at(loc) {"(A.1)"} else {"(1.1)"},counter(heading).at(loc).at(0,default:0),n)
  set math.equation(numbering:n=>context {eq-label(here(),n)},number-align:right)
  set heading(numbering:"1.1.")
  let head(body,level:1,strong-one:true)=block(width:100%,above:if level==1 {19.93pt} else if level==2 {11.95pt} else {8.97pt},below:2.99pt,sticky:true,{
    set par.line(numbering:none)
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    let r=if level==1 and strong-one {strong(body)} else if level>1 {emph(body)} else {body}
    align(if level==2 {center} else {left},at(r,n:if level==1 {10.04pt} else {size}))
  })
  show heading:it=>context {
    let ns=counter(heading).at(it.location())
    let label=if it.numbering==none {[]} else {[#numbering(it.numbering,..ns)#h(4pt)]}
    head(label+it.body,level:it.level)
  }
  show heading.where(level:1):it=>{counter(math.equation).update(0); it}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,{
    set par.line(numbering:none)
    set par(first-line-indent:0pt,justify:false,leading:1.3pt,spacing:1.3pt)
    align(center,at([#it.supplement #it.counter.display(it.numbering). #it.body],n:8.7pt))
  })
  show ref:it=>context {
    let f=it.element
    if f!=none and f.func()==math.equation and f.numbering!=none {
      let loc=f.location()
      link(loc,eq-label(loc,counter(math.equation).at(loc).first()))
    } else if f!=none and f.func()==figure and f.kind in (image,table) and f.numbering!=none {
      let loc=f.location()
      link(loc,[#lower(f.supplement)~#numbering(f.numbering,..f.counter.at(loc))])
    } else {it}
  }
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:8.7pt,top-edge:8.7pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    v(71.47pt)
    block(width:100%,below:26.43pt,sticky:true,strong(at(meta.title,n:17pt)))
    if aa.len()>0 {
      block(width:100%,below:7.32pt,strong(at(aa.map(a=>{
        let ns=affiliations(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup().join(",")
        [#name(a)#if ns!="" {super(ns)}]
      }).join(", ",last:" and "),n:10.5pt)))
      for (i,k) in keys.enumerate() {
        block(width:100%,below:1pt,at([#super(str(i+1)) #unit(k)],n:8.97pt))
      }
      if mails.len()>0 {block(width:100%,below:7pt,at([Email address for correspondence: #mails.map(mail).join("; ")],n:8.97pt))}
    }
    if "abstract" in slots {
      v(if aa.len()>0 {49.93pt} else {33pt}); line(length:100%,stroke:.4pt);v(11.7pt)
      set par(first-line-indent:0pt,justify:true,leading:lead,spacing:lead)
      slots.abstract
    }
    let msc=get("msc_codes")
    if has(msc) {block(width:100%,above:6pt,at([MSC codes: #msc],n:8.97pt))}
  }
  {
    slots.body
    if not blind and "acknowledgements" in slots {head([Acknowledgements]);slots.acknowledgements}
    if not blind {
      for (key,title) in (("funding_statement","Funding"),("competing_interests","Declaration of interests"),("data_availability","Data availability statement"),("author_contributions","Author contributions")) {
        if has(get(key)) {head(title);get(key)}
      }
    }
    if "appendix" in slots {
      appendix.update(true)
      counter(heading).update(0)
      set heading(numbering:"A.1.")
      slots.appendix
    }
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      head([REFERENCES])
      set text(size:8.73pt,top-edge:8.73pt)
      set par(first-line-indent:0pt)
      ({render-bib(slots.at("bib_manual", default: none), leading:if double {11.2pt} else {1.23pt}, entry-spacing:if double {11.2pt} else {1.23pt});
        if slots.bib_entries.len()>0{oni-bib-default(mode:"stack",entries:slots.bib_entries,leading:if double {11.2pt} else {1.23pt},entry-spacing:if double {11.2pt} else {1.23pt})}})
    }
  }
}
