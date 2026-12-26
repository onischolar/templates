#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(v)=v not in (none,"",[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:12pt,w:"regular",sty:"normal")=text(c,font:latin-serif,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:sty,lang:"en",region:"GB")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let wrap(v)=v.replace(regex("[@._+/-]"),u=>u.text+str(sym.zws))
 let mail(v)=link("mailto:"+v,wrap(v))
 let moving(v)=v
 let short(v)=if v.clusters().len()>140{short-word(v,137,suffix:"…")}else{v}
 let run-title=short(if ok(p("short_title")){p("short_title")}else{meta.title})
 let run-auth=if authors.len()==0{""}else{short(if ok(p("author_short")){p("author_short")}else{authors.map(a=>a.name).join(", ")})}
 let hd(v)=T(moving(v),z:10pt)
 let limited(v)={
   let x=v
   while x.len()>12 and measure(hd(x),width:220pt).height > 33.1pt{x=short-word(x.replace(regex("…$"),""),calc.max(1,x.clusters().len()-8),suffix:"…")}
   hd(x)
 }
 let pg-head=context{
    let n=counter(page).get().first()
    if n>1{
     set par(leading:1.5pt,spacing:1.5pt,justify:false)
     block(width:100%,height:33.3pt,align(top,if calc.rem(n,2)==0{grid(columns:(1fr,1fr),gutter:12pt,align:(top+left,top+right),limited(run-auth),limited(run-title))}
      else{grid(columns:(1fr,1fr),gutter:12pt,align:(top+left,top+right),limited(run-title),limited(run-auth))}))
    }
 }
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:25mm,top:30mm,bottom:20mm),header:pg-head,header-ascent:7.38pt)
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",region:"GB")
 set par(leading:1.8pt,spacing:4.8pt,justify:true)
 for a in authors{B(T(a.name,sty:"italic"),below:1.8pt)}
 let doi=p("doi")
 let doi-url=if not ok(doi){""}else if doi.starts-with("https://doi.org/"){doi}else{"https://doi.org/"+doi}
 let ids=if doi-url.match(regex("^https://doi[.]org/10[.][0-9]+/[^ ]+$"))!=none{[DOI: #link(doi-url,wrap(doi-url))#linebreak()]}else{[]}
 B(align(right,[#ids ISSN 1333-1124#linebreak()eISSN 1849-1391]),above:24pt,below:30pt)
 B({set par(leading:2.1pt,spacing:2.1pt,justify:false);align(center,T(upper(meta.title),z:14pt,w:"bold"))},below:if ok(s("abstract")) and not ok(p("udc")){48pt}else{30pt},sticky:true)
 if ok(p("udc")){B(align(right,[UDC #p("udc")]),below:18pt)}
 let indent=if meta.at("first_indent",default:true){10mm}else{0pt}
 if ok(s("abstract")){
   B(align(center,T([Summary],w:"bold")),below:21pt,sticky:true)
   {set par(first-line-indent:(amount:indent,all:true));s("abstract")}
 }
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 if kw.len()>0{B([#emph[Key words:] #kw.join(", ")],above:18pt,below:12pt)}
 set heading(numbering:"1.1.")
 show heading:it=>context{
   let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.5em)]}
   B(T(n+it.body,w:if it.level==1{"bold"}else{"regular"}),above:if it.level==1{12pt}else{9pt},below:if it.level==1{6pt}else{3pt},sticky:true)
 }
 let back(c)=B(T(c,w:"bold"),above:12pt,below:6pt,sticky:true)
 show figure.where(kind:image):set figure(supplement:[Fig.])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>context{
   let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())) #h(.35em)]}
   if it.kind==table{T(n+it.body,z:10pt)}else{align(center,T(n+it.body,z:10pt))}
 }
 set figure(gap:6pt)
 show figure.where(kind:table):set block(below:12pt)
 set table(inset:4pt,align:center,stroke:.5pt)
 show table.header:set text(weight:"bold")
 show table.cell.where(y:0):set table.cell(stroke:(top:1pt,bottom:.5pt))
 set math.equation(numbering:"(1)",number-align:right,supplement:none)
 show math.equation.where(block:true):it=>{
   block(width:100%,above:6pt,below:6pt,pad(left:20mm,align(left,it)))
 }
 show ref:it=>if it.element!=none and it.element.func()==math.equation and it.element.numbering!=none{
    let e=it.element
    link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))
 }else{it}
 if ok(s("body")){{set par(first-line-indent:(amount:indent,all:true));s("body")}}
 if named and (ok(s("acknowledgements")) or ok(p("funding"))){
   back([ACKNOWLEDGEMENTS])
   if ok(s("acknowledgements")){s("acknowledgements")}
   if ok(p("funding")){B(p("funding"),above:4.8pt)}
 }
 if named and ok(s("declaration")){back([DECLARATION]);s("declaration")}
 let bib=slots.at("bib_entries",default:())
 if slots.at("bibliography",default:none) not in (none,[],[ ]) {
   back([REFERENCES])
   set text(size:10pt,top-edge:10pt)
   {render-bib(slots.at("bib_manual", default: none),hanging-indent:10mm,leading:1.55pt,entry-spacing:3pt);if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:10mm,leading:1.55pt,entry-spacing:3pt)}}
 }
 let affiliation={
   if authors.len()>0{
     let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
     let all=authors.map(units).flatten()
     let keys=all.map(u=>u.name).dedup()
     let addr(k)={let u=all.find(x=>x.name==k and ok(x.at("name_en",default:"")));if u==none{k}else{u.name_en}}
     for k in keys{
       let owners=authors.filter(a=>units(a).any(u=>u.name==k))
       B(T(owners.map(a=>a.name).join(", ")),below:1.8pt,sticky:true)
       B(T(addr(k)),below:4.8pt)
     }
     let solo=authors.filter(a=>units(a).len()==0)
     if solo.len()>0{B(T(solo.map(a=>a.name).join(", ")),below:4.8pt)}
     for a in authors{
       let e=a.at("email",default:"")
       if ok(e) and a.at("corresponding",default:false){B(T([#a.name: #mail(e)]),below:1.8pt)}
       let u=a.at("orcid",default:"")
       if ok(u){
        let url=if u.starts-with("https://orcid.org/"){u}else if u.starts-with("http://orcid.org/"){"https://"+u.slice(7)}else{"https://orcid.org/"+u}
        if url.match(regex("^https://orcid[.]org/[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9Xx]$"))!=none{B(T([#a.name, ORCID iD: #link(url,wrap(url))]),below:1.8pt)}
       }
     }
   }
 }
 if named and (authors.len()>0 or ok(p("submitted"))){
   let record=block(width:100%,breakable:true,grid(columns:(.40fr,.60fr),gutter:10pt,align:(top+left,top+left),
     if ok(p("submitted")){T([Submitted: #p("submitted")])}else{[]},affiliation))
   context{
      if measure(record,width:453.5pt).height < 520pt{place(bottom,scope:"parent",float:true,clearance:9pt,record)}
      else{record}
   }
 }
 if ok(s("appendix")){pagebreak(weak:true);back([Appendix]);s("appendix")}
}
