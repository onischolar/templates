#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif,latin-sans
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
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
  let journal=if get("venue")=="proceedings" {[Acta Polytechnica CTU Proceedings]} else {[Acta Polytechnica]}
  let date=get("preprint_date")
  let preprint=[PREPRINT#if filled(date) {[ #date]}]
  let width=210mm - 115.2pt
  let side=latin-sans.at(4)
  let face=latin-serif.at(4)
  let f(body,s)=text(font:face,size:s,top-edge:s,bottom-edge:0pt,body)
  let sans(body,s)=text(font:side,size:s,top-edge:s,bottom-edge:0pt,body)
  let railstep=(788.27pt - 75.86pt)/59
  let upper-rule=stroke(paint:black,thickness:.4pt)
  set document(title:meta.title,author:aa.map(name))
  set text(font:face,size:9.96pt,top-edge:9.96pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:9.96pt,all:false))
  set columns(gutter:21.6pt)
  set page(paper:"a4",binding:left,columns:2,margin:(inside:64.8pt,outside:50.4pt,top:67.89pt,bottom:63.6pt),
    header-ascent:15.94pt,footer-descent:15.03pt,
    header:context {
      let p=counter(page).get().first()
      let odd=calc.odd(p)
      set par(first-line-indent:0pt,justify:false)
      for i in range(60) {
        let y=68.89pt + i*railstep
        place(top+left,dx:-21.2pt,dy:y,block(width:11pt,align(right,f(str(i+1),6.97pt))))
        place(top+right,dx:23.1pt,dy:y,block(width:12pt,align(right,f(str(i+61),6.97pt))))
      }
      if p==1 {
        f(emph(journal),8.97pt)
        place(top+right,dy:53.94pt,sans(strong(preprint),8.97pt))
      } else {
        let auth=if not blind and filled(get("running_authors")) {get("running_authors")} else {""}
        let short=if measure(f(auth,9.96pt)).width < width*.64 {auth} else {""}
        let running=if filled(get("running_title")) {get("running_title")} else {meta.title}
        let safe-title=if measure(f(emph(running),9.96pt)).width < width*.62 {running} else {""}
        if odd {
          place(top+left,dy:30.04pt,sans(strong(preprint),9.96pt))
          align(right,f(emph(safe-title),9.96pt))
        } else {
          place(top+right,dy:30.04pt,sans(strong(preprint),9.96pt))
          grid(columns:(1fr,auto),f(short,9.96pt),f(smallcaps(journal),9.96pt))
        }
        place(top+left,dy:55.87pt,line(length:width,stroke:upper-rule))
      }
    },
    footer:context align(if calc.odd(counter(page).get().first()) {right} else {left},
      f(str(counter(page).get().first()),8.97pt)))
  set heading(numbering:"1.1.")
  show heading.where(level:4):set heading(numbering:none,outlined:false)
  show heading.where(level:5):set heading(numbering:none,outlined:false)
  show heading.where(level:6):set heading(numbering:none,outlined:false)
  let headingtext(body,level:1)={
    let s=if level==1 {12.95pt} else {10.96pt}
    block(width:100%,above:if level==1 {9.96pt} else {7.97pt},below:3.7pt,sticky:true,
      f(smallcaps(body),s))
  }
  show heading:it=>context {
    let n=counter(heading).at(it.location())
    let tag=if it.numbering==none or it.level>3 {""} else {numbering(it.numbering,..n)}
    if it.level>3 {block(width:100%,above:7.97pt,below:3.7pt,sticky:true,f(strong(it.body),9.96pt))}
    else {headingtext(if tag=="" {it.body} else {[#strong(tag) #it.body]},level:it.level)}
  }
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:7pt,below:7pt)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:it=>{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,f([#smallcaps[#it.supplement #it.counter.display(it.numbering).] #it.body],8.97pt))
  }
  set table(stroke:(_,y)=>(top:if y in (0,1) {.5pt}),inset:(x:5pt,y:1pt))
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show table:it=>block(breakable:true,stroke:(bottom:.5pt),it)

  let front=block(width:100%,breakable:true,{
    set par(first-line-indent:0pt,justify:false)
    v(17.12pt)
    block(width:100%,inset:(x:19.2pt),below:18.8pt,{
      set par(leading:1.5pt,spacing:1.5pt)
      align(center,f(strong(upper(meta.title)),12.45pt))
    })
    if aa.len()>0 {
      block(width:100%,inset:(x:10.62pt),below:6.1pt,{
        align(center,f(aa.map(a=>{
          let lab=own(a).map(x=>x.name).dedup().map(k=>numbering("a",keys.position(q=>q==k)+1))
          let corr=a.at("corresponding",default:false)==true
          let tags=if corr {lab+("*",)} else {lab}
          [#smallcaps(name(a))#if tags.len()>0 {super(emph(tags.join(",")))}]
        }).join(", "),11.96pt))
      })
      block(width:100%,inset:(x:10.62pt),{
        set par(leading:5.13pt,spacing:5.13pt)
        for (i,k) in keys.enumerate() {
          block(width:100%,below:5.13pt,grid(columns:(8.58pt,1fr),f(emph(numbering("a",i+1)),7.97pt),f(emph(unit(k)),8.97pt)))
        }
        for a in aa {
          let present=a.at("present_address",default:"")
          let note=a.at("note",default:"")
          let details=("department","location","address","orcid").map(k=>a.at(k,default:"")).filter(filled)
          let extra=details + (if filled(present){("Present address: "+present,)}else{()}) + (if filled(note){(note,)}else{()})
          if extra.len()>0 {block(width:100%,below:5.13pt,inset:(left:8.58pt),f(emph([#name(a): #extra.join(", ")]),8.97pt))}
        }
        for a in aa.filter(a=>a.at("corresponding",default:false)==true) {
          let em=a.at("email",default:"")
          if filled(em) {block(width:100%,below:5.13pt)[#super("*") #f([corresponding author: #mail(em)],8.97pt)]}
        }
      })
    }
    block(width:100%,inset:(x:19.2pt),above:10.57pt,below:8.6pt,{
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
      if "abstract" in slots {block(width:100%)[#smallcaps[Abstract.] #slots.abstract]}
      let kw=meta.at("keywords_list",default:())
      if kw.len()>0 {block(width:100%,above:8pt)[#smallcaps[Keywords:] #kw.join(", ").]}
    })
    line(length:width,stroke:upper-rule)
  })
  let article={
    slots.body
    if "symbols" in slots {headingtext([List of symbols],level:2);slots.symbols}
    if not blind and "acknowledgements" in slots {headingtext([Acknowledgements],level:2);slots.acknowledgements}
    if filled(get("declarations")) and not blind {headingtext([Statements and Declarations],level:2);get("declarations")}
    if (slots.bibliography not in (none,[])) {
      headingtext([References],level:2)
      set text(size:8.97pt,top-edge:8.97pt)
      render-bib(slots.at("bib_manual", default: none), leading: 2pt, entry-spacing: 2pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:2pt,entry-spacing:2pt)}
    }
    if "appendix" in slots {
      heading(numbering:none)[#strong[A.] Appendices]
      counter(heading).update(0)
      set heading(numbering:(..n)=>[A.#numbering("1.1.",..n.pos())],supplement:[Appendix])
      show heading.where(level:1):it=>context {
        let n=counter(heading).at(it.location())
        let tag=if it.numbering==none {""} else {numbering(it.numbering,..n)}
        headingtext(if tag=="" {it.body} else {[#strong(tag) #it.body]},level:2)
      }
      slots.appendix
    }
  }
  context {
    if measure(front,width:width).height + 36pt < 710.4pt {
      place(top,scope:"parent",float:true,clearance:10.78pt,front)
      article
    } else {
      page(columns:1,front)
      article
    }
  }
}