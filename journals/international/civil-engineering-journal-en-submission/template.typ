#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  show figure.where(kind: image): it => context {
    let step = 18pt
    if it.placement == none {
      block(above: step, below: 12pt, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let nm(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(x=>has(x.name))
  let unit(u)=if has(u.at("name_en",default:"")) {u.name_en} else {u.name}
  let keys=aa.map(a=>own(a).map(u=>u.name)).flatten().dedup()
  let units=aa.map(own).flatten()
  let names=keys.map(n=>{
    let match=units.filter(u=>u.name==n)
    let english=match.find(u=>has(u.at("name_en",default:"")))
    if english!=none {unit(english)} else {unit(match.first())}
  })
  let corr=aa.filter(a=>a.at("corresponding",default:false)==true)
  let addr=59.65pt
  let face=latin-serif
  let accent=rgb("#c00000")
  let span(body,size)=text(size:size,top-edge:size,bottom-edge:0pt,body)
  let jr=[Civil Engineering Journal]
  let lead=2pt
  set document(title:meta.title,author:aa.map(nm))
  set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:11.9pt,all:true))
  set page("a4",margin:(x:addr,top:59.6pt,bottom:56.7pt),header-ascent:13.3pt,footer-descent:24.2pt,
    header:context {
      if counter(page).get().first()>1 {
        set par(first-line-indent:0pt,justify:false)
        span(strong(emph(jr)),8pt)
      }
    },
    footer:context {
      set par(first-line-indent:0pt,justify:false)
      align(center,span(str(counter(page).get().first()),10pt))
    })
  let local-head(body,level:1)=block(width:100%,above:if level==1 {12pt} else {10pt},below:6pt,
    sticky:true,span(text(fill:accent,strong(body)),if level==1 {12pt} else {10pt}))
  set heading(numbering:"1.1.")
  show heading:it=>context {
    let n=if it.numbering==none {""} else {numbering(it.numbering,..counter(heading).at(it.location()))}
    local-head(if n=="" {it.body} else {[#n #it.body]},level:it.level)
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:it=>align(center,span(strong([#it.supplement #it.counter.display(it.numbering). #it.body]),9pt))
  set table(align:center,stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)} else {none},inset:(x:7pt,y:3pt))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show table:set text(size:9pt,top-edge:9pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"a")
  set footnote.entry(separator:line(length:85pt,stroke:.4pt))
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))

  v(-22.2pt)
  block(width:100%,{
    set par(first-line-indent:0pt,justify:false)
    align(center,{
      block(width:100%,below:13pt,span([Available online at #link("https://www.civilejournal.org/")[www.CivileJournal.org]],9pt))
      block(width:100%,below:11.1pt,span(text(font:("Cambria",)+latin-serif,strong(jr)),20pt))
      span(text(font:("Cambria",)+latin-serif,[(E-ISSN: 2476-3055; ISSN: 2676-6957)]),8.5pt)
    })
  })
  v(83.4pt)
  block(width:100%,inset:(left:28.35pt,right:9.9pt),below:34pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    align(center,span(meta.title,17pt))
  })
  if aa.len()>0 {
    block(width:100%,inset:(left:28.35pt,right:9.9pt),below:if names.len()>0 {17pt} else {32pt},{
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      align(center,span(aa.map(a=>{
        let ids=own(a).map(u=>str(keys.position(n=>n==u.name)+1)).dedup()
        let star=if corr.contains(a) {"*"} else {""}
        [#nm(a)#if ids.len()>0 or star!="" {super(ids.join(", ")+if star!="" and ids.len()>0 {", *"} else {star})}]
      }).join(", "),13pt))
    })
  }
  if names.len()>0 {
    block(width:100%,inset:(left:28.35pt,right:9.9pt),below:24pt,{
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
      for (i,u) in names.enumerate() {
        block(width:100%,below:7.4pt,align(center,span(emph([#super(str(i+1)) #u]),8pt)))
      }
    })
  }
  let emails=corr.map(a=>a.at("email",default:"")).filter(has).dedup()
  if emails.len()>0 {
    show footnote:it=>hide(it)
    footnote(numbering:_=>"*",text(font:("Cambria",)+latin-serif,[Corresponding author: #emails.map(mail).join("; ")]))
  }
  let kw=meta.at("keywords_list",default:())
  if "abstract" in slots or kw.len()>0 {
    block(width:100%,inset:(left:28.35pt,right:9.9pt),below:25pt,breakable:true,{
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
      line(length:100%,stroke:.5pt)
      v(8pt)
      if "abstract" in slots {
        block(width:100%,above:0pt,below:8pt,sticky:true,span(strong[Abstract],9pt))
        block(width:100%,below:10pt,span(slots.abstract,9pt))
      }
      if kw.len()>0 {span([#emph[Keywords:] #kw.join("; ")],8pt);v(4pt)}
      line(length:100%,stroke:.5pt)
    })
  }
  slots.body
  if "appendix" in slots {heading[Appendix];slots.appendix}
  let declaration(k,safe,fallback:"")={
    let value=if not blind and has(get(k)){get(k)}else{get(safe)}
    if has(value){value}else{fallback}
  }
  let disclosures=(
    ([Author Contributions],declaration("contributions","contributions_blind")),
    ([Data Availability Statement],declaration("data_availability","data_availability_blind")),
    ([Funding],declaration("funding_statement","funding_statement_blind",fallback:if get("funding_status")=="none"{"Funding information is not available."}else{""})),
    ([Conflicts of Interest],declaration("conflicts","conflicts_blind",fallback:if get("conflict_status")=="none"{"The authors declare no conflict of interest."}else{""})),
  )
  heading[Declarations]
  for (i,(label,record)) in disclosures.enumerate() {
    if i==3 and not blind and has(slots.at("acknowledgements",default:none)){
      heading(level:2)[Acknowledgements]
      block(width:100%,slots.acknowledgements)
    }
    heading(level:2,label)
    if has(record){block(width:100%,record)}
  }
  if slots.bibliography not in (none,[],[ ]) {
    heading[References]
    set text(size:9pt,top-edge:9pt)
    {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1.8pt,entry-spacing:4pt)}}
  }
}
