#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k=="ai-declaration" {"ai-declaration-blind"} else if (meta.is_blind) and k in ("data-availability",) {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let grouped=mode=="main" and g("layout_mode",d:"embedded")=="grouped"
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let section(k,title,allow:true,tail:none)={
    let parts=(if allow{s(k)}else{none},tail).filter(has)
    if parts.len()>0{
      heading(numbering:none,title)
      parts.join(parbreak())
    }
  }
  let toc-content()=context{
    let art=block(width:234pt,{
      show figure:f=>f.body
      s("toc-graphic")
    })
    let height=measure(art,width:234pt).height
    let ratio=if height>126pt{126pt/height*100%}else{100%}
    align(center,scale(x:ratio,y:ratio,reflow:true,art))
  }
  let refs()=section("bib_manual",[References],allow:not has(s("bibliography")),tail:if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)})
  let notice(body)=block(width:100%,above:6pt,below:6pt,text(style:"italic",body))
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("jafc-art-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:fnum(f),numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jafc-deferred-art>])
  }
  show ref:r=>context {
    let x=r.element
    if x!=none and x.func()==figure and x.kind in (image,table) and query(<jafc-deferred-art>).any(m=>m.value.origin==x.location()){
      let name=if r.supplement==auto{x.supplement}else{r.supplement}
      link(dest(x.kind,fnum(x)),[#if name!=none{[#name ]}#numbering(x.numbering,fnum(x))])
    }else{r}
  }
  let deferred(k,legends:false)=context {
    let items=query(<jafc-deferred-art>).map(m=>m.value).filter(m=>m.kind==k)
    if legends{
      let captions=items.filter(x=>x.title!=none).map(x=>{
        block(width:100%,above:6pt,[#strong[#x.supplement #numbering(x.numbering,x.n).] #x.title])
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      })
      if captions.len()>0 or has(s("figure-legends")){pagebreak(weak:true)}
      section("figure-legends",[Figure Captions],tail:captions.join())
      return
    }
    if items.len()>0 and k==table{pagebreak(weak:true)}
    for x in items{
      if k==image{pagebreak(weak:true)}
      pdf.artifact([#metadata(none)#dest(k,x.n)])
      block(width:100%,above:10pt,below:6pt,sticky:true,[#strong[#x.supplement #numbering(x.numbering,x.n)#if k==table{[.]}] #if k==table and x.title!=none{x.title}])
      if k==table{
        {
          counter(footnote).update(0)
          set footnote(numbering:n=>text(style:"italic",numbering("a",n)))
          x.body
        }
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }else{
        align(center,x.body)
      }
      x.footnotes
    }
  }
  let title-line()=if has(meta.title){block(width:100%,below:10pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:16pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show selector(figure.caption).or(table.cell):set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show table:set text(size:10pt)
  set table(inset:(x:4pt,y:4pt))
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let supplement(k,t,front:false)=if has(s(k)){
    heading(numbering:none,t)
    if front {
      title-line()
      if named and authors.len()>0 {block(width:100%,below:8pt,align(center,authors.map(a=>a.name).join(", ")))}
    }
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
    show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s(k)
    if front {refs()}
  }
  if mode in ("supporting","review-only"){
    if mode=="supporting" {supplement("supporting-information",[Supporting Information],front:true)}
    else {supplement("review-only",[Information for Review Only],front:true)}
    return
  }
  if mode=="toc-graphic"{
    set page(width:234pt,height:126pt,margin:0pt,header:none,footer:none,numbering:none)
    if has(s("toc-graphic")){toc-content()}
    return
  }
  title-line()
  if named and authors.len()>0{
    block(width:100%,below:8pt,align(center,authors.map(a=>[
      #a.name
      #let indices=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      #if indices.len()>0{super(indices.join(","))}
      #if a in contacts{super([\*])}
    ]).join(", ")))
    for (i,u) in orgs.enumerate(){
      block(width:100%,below:4pt,align(center,[#super(str(i+1)) #u]))
    }
    for a in contacts{
      if has(a.at("email",default:"")){block(width:100%,below:4pt,align(center,[*Correspondence:* #a.email]))}
    }
    if has(s("author-note")){block(width:100%,below:6pt,s("author-note"))}
    if has(g("correspondence_phone")){block(width:100%,below:6pt,align(center,[*Phone:* #g("correspondence_phone")]))}
  }
  if (has(meta.title) or authors.len()>0) and (has(s("abstract")) or meta.keywords_list.len()>0 or has(s("body"))){pagebreak(weak:true)}
  {
    set par.line(numbering:if g("line_numbers",d:true) and mode=="main"{n=>text(str(n),size:9pt)}else{none},number-clearance:12pt,numbering-scope:"document")
    section("abstract",[Abstract])
  }
  if meta.keywords_list.len()>0 {
    block(width:100%,above:6pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])
  }
  if (has(s("abstract")) or meta.keywords_list.len()>0) and has(s("body")){pagebreak(weak:true)}
  let pieces(c, art:false) = if has(c) {
    c.at("children",default:(c,)).fold(([],),(a,x)=>{
      if x.func()==parbreak {a+([],)}
      else if art and (x.func() in (figure,table) or (x.has("child") and x.child.func()==(context none).func())) {a+(x,[])}
      else {a.slice(0,-1)+(a.last()+x,)}
    }).filter(has)
  } else { () }
  let art-refs(c) = if c.func()==ref {(c.target,)}
    else if c.has("children"){c.children.map(art-refs).flatten()}
    else if c.has("body"){art-refs(c.body)}
    else if c.has("child"){art-refs(c.child)}
    else {()}
  let specialty-art(body:none) = context {
    let art=("schemes","charts","graphs").map(k=>pieces(s(k),art:true).map(c=>(key:k,body:c))).flatten()
    let paras=pieces(body)
    let found=query(<jafc-special-position>).map(m=>m.value)
    let first=range(art.len()).map(i=>paras.position(p=>found.any(m=>m.index==i and m.target!=none and m.target in art-refs(p) and query(m.target).len()==1)))
    let order=range(art.len()).sorted(key:i=>if first.at(i)==none { paras.len() } else { first.at(i) })
    let put(i) = {
      let item=art.at(i)
      let special=item.key!="graphs"
      let label=if item.key=="schemes"{[Scheme]}else{[Chart]}
      let prior=order.slice(0,order.position(j=>j==i)).filter(j=>art.at(j).key==item.key and found.any(m=>m.index==j and m.image))
      show figure.where(kind:image):set figure(supplement:label,numbering:_=>str(prior.len()+1)) if special
      show figure.where(kind:image):set figure.caption(position:top) if special
      show figure:f=>context{
        pdf.artifact([#metadata((index:i,target:f.at("label",default:none),image:f.kind==image))<jafc-special-position>])
        f
      }
      item.body
      if special and found.any(m=>m.index==i and m.image) {counter(figure.where(kind:image)).update(n=>calc.max(n - 1,0))}
      parbreak()
    }
    for (i,p) in paras.enumerate(){
      p
      parbreak()
      for j in order.filter(j=>first.at(j)==i){put(j)}
    }
    for j in order.filter(j=>first.at(j)==none){put(j)}
  }
  {
    set par.line(numbering:if g("line_numbers",d:true) and mode=="main"{n=>text(str(n),size:9pt)}else{none},number-clearance:12pt,numbering-scope:"document")
    show figure.where(kind:image):f=>if grouped{record(f)}else{f}
    show figure.where(kind:table):f=>if grouped{record(f)}else{f}
    show heading:h=>{
      if mode=="main" and h.body in ([Conclusion],[Conclusions],[Summary]){
        text(size:12pt,weight:"regular",style:"normal",h.body)+[. ]
      }else{h}
    }
    let narrative() = {
    let after-conclusion=false
    for node in s("body").at("children",default:(s("body"),)){
      if after-conclusion and node.func() in (parbreak,[ ].func()){continue}
      if after-conclusion and node.func()!=(context none).func(){after-conclusion=false}
      if mode=="main" and node.func()==heading and node.body in ([Conclusion],[Conclusions],[Summary]){
        after-conclusion=true
      }
      node
    }
    }
    if grouped { narrative() } else { specialty-art(body:narrative()) }
  }
  section("abbreviations",[Abbreviations Used])
  section("acknowledgements",[Acknowledgments],allow:named,tail:s("ai-declaration"))
  section("supporting-note",[Supporting Information])
  section("author-contributions",[Author Contributions],allow:named)
  section("competing-interests",[Competing Interests],allow:named)
  section("data-availability",[Data Availability Statement])
  if has(s("appendix")){ context {
    let saved-counters = (counter(heading), counter(figure.where(kind: image)), counter(figure.where(kind: table)), counter(math.equation)).map(c => (c, c.get()))
    let counters=(counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation))
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:"A.1")
    show heading.where(level:1):h=>{
      for c in counters { c.update(0) }
      context block(width:100%,above:16pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()).#if h.body!=[Appendix]{[ #h.body]}]))
    }
    let appendix-number(n)=numbering("A.1",counter(heading).get().first(),n)
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.at("depth",default:1)==1){heading(level:1)[Appendix]}
    a
    for (c, n) in saved-counters { c.update(n) }
  } }
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true)}
  refs()
  section("funding",[Funding],allow:named)
  if grouped{
    deferred(image,legends:true)
    deferred(table)
  }else{section("figure-legends",[Figure Captions])}
  if has(s("tables")){s("tables")}
  if grouped{
    deferred(image)
    specialty-art()
  }
  if has(s("figures")){s("figures")}
  if mode=="main" {
    for (k,t) in (("supporting-information",[Supporting information]),("review-only",[Review-only information])) {
      if has(s(k)){notice([#t: export separately using Document output → #t.])}
    }
  }
  if has(s("toc-graphic")){
    heading(numbering:none)[TOC Graphic]
    block(width:100%,toc-content())
  }
  if mode=="preview"{
    for (k,t) in (("supporting-information",[Supporting Information]),("review-only",[Information for Review Only])){
      if has(s(k)){pagebreak(weak:true)}
      supplement(k,t)
    }
  }
}
