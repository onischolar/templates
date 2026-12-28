#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let ms=meta.lang_code=="ms"
  let t(a,b)=if ms {a}else{b}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let aa=if meta.is_blind {()}else{meta.authors}
  let lead=8.7pt
  let rt=if has(g("running_title")){g("running_title")}else{
    let words=meta.title.split(" ")
    let short=""
    for word in words{
      let n=if short==""{word}else{short+" "+word}
      if n.len()>60{break}
      short=n
    }
    if short!=""{short}else{meta.title}
  }
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=aa.map(units).flatten().dedup()
  set document(title:meta.title,author:aa.map(nm))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:meta.lang_code)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right,
    header:context if counter(page).get().first()>1{set text(size:10pt);align(left,block(width:100%,rt))})
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  let next()=pagebreak(weak:true)
  let head(c)=block(width:100%,sticky:true,above:20.7pt,below:lead,align(left,c))
  set heading(numbering:none)
  show heading:h=>{
    if h.level==1 {head(strong(upper(h.body)))}
    else if h.level==2 {head(strong(h.body))}
    else if h.level==3 {head(strong([#h.body.]))}
    else {head(emph(strong([#h.body.])))}
  }
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.element.location(),r.element.body)}else{r}
  set math.equation(numbering:"[1]",number-align:right)
  show math.equation.where(block:true):set block(above:27.6pt,below:27.6pt)
  show figure.where(kind:table):set figure(supplement:t([Jadual],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Rajah],[Figure]))
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure.caption:set align(left)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,if c.kind==table{[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)]}else{[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering).]}] #c.body]}))
  align(left,rt)
  if aa.len()>0 {
    next()
    align(left,strong(meta.title))
    v(lead)
    let names=aa.map(a=>[#nm(a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
    if names.len()>1{[#names.slice(0,-1).join([, ]) #t([dan],[and]) #names.last()]}else{names.join()}
    parbreak()
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    if aa.any(a=>has(a.at("email",default:""))) {
      v(lead)
      t([Alamat e-mel:],[E-mail addresses:])
      parbreak()
      for a in aa.filter(a=>has(a.at("email",default:""))){[#link("mailto:"+a.email,a.email) (#nm(a))];parbreak()}
    }
    if has(g("correspondence_details")){v(lead);g("correspondence_details");parbreak()}
    if aa.any(a=>a.at("corresponding",default:false)){t([\*Penulis koresponden],[\*Corresponding author]);parbreak()}
    context {
      let figs=query(figure).filter(f=>f.kind==image).len()
      let tables=query(figure).filter(f=>f.kind==table).len()
      let captured=query(<art-item>).map(m=>m.value)
      if captured.len()>0{tables+=captured.filter(x=>x.kind==table and x.n==none).len()}
      if figs+tables>0 or has(g("illustration_colour_counts")){
        v(lead)
        t([Senarai Jadual/Rajah:],[List of Table/Figure:])
        parbreak()
        [#t([Jadual],[Table]) = #tables]
        parbreak()
        [#t([Rajah],[Figure]) = #figs]
        if has(g("illustration_colour_counts")){parbreak();g("illustration_colour_counts")}
      }
    }
  }
  let abs(c,title,keys,malay)=if has(c) or has(title){
    next()
    set text(lang:if malay{"ms"}else{"en"})
    if has(title){align(left,strong(title))}
    if has(c){head(strong(if malay{[ABSTRAK]}else{[ABSTRACT]}));c}
    if has(keys){parbreak();[#strong(if malay{[Kata kunci:]}else{[Keywords:]}) #keys]}
  }
  let keys=meta.at("keywords_list",default:()).sorted(key:x=>lower(x)).join(", ")
  let same=if ms{s("abstract-ms")}else{s("abstract-en")}
  let primary=if has(s("abstract")) and has(same){[#s("abstract")#parbreak()#same]}else if has(s("abstract")){s("abstract")}else{same}
  abs(primary,meta.title,keys,ms)
  let other=if ms{s("abstract-en")}else{s("abstract-ms")}
  if has(other){abs(other,g("translated_title"),g("translated_keywords"),not ms)}
  if has(s("body")){next()}
  let art-data(f,group)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,label:f.at("label",default:none),body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(tbl,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:t([Jadual],[Table]),label:none,body:tbl,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  let capture(c,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      block(above:6pt,below:6pt,[#t([Letakkan], [Insert]) #f.supplement #num #t([di sini], [here])])
    }
    show table:tbl=>{raw-data(tbl,group);pdf.artifact(block(above:6pt,below:6pt,t([Letakkan jadual di sini], [Insert table here])))}
    c
  }
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh {pagebreak(weak:true)}
      let caption-label=item.supplement
      let title=if item.numbering!=none and item.n!=none {block(width:100%,above:if item.kind==image {5pt}else{0pt},below:5pt,sticky:kind==table or item.kind==table,if item.kind==table{[#strong[#caption-label #numbering(item.numbering,item.n)]#linebreak()#emph(item.title)]}else{[#strong[#caption-label #numbering(item.numbering,item.n).] #item.title]})} else {item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }

  if has(s("body")){capture(s("body"))}
  if not meta.is_blind and has(s("acknowledgements")){head(strong(t([PENGHARGAAN],[ACKNOWLEDGEMENTS])));s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    head(strong(t([RUJUKAN],[REFERENCES])))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  if has(s("figures")){capture(s("figures"),group:1)}
  if has(s("tables")){capture(s("tables"),group:1)}
  replay()
  if has(s("appendix")) {
    next()
    head(strong(t([DATA TAMBAHAN],[SUPPLEMENTARY DATA])))
    set heading(numbering:"A.1",supplement:t([Lampiran],[Appendix]))
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [#t([Lampiran],[Appendix]) #counter(heading).display(h.numbering) #h.body])
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    for el in nodes {
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
      el
    }
  }
}
