#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let slots = if meta.is_blind {slots + ("genai-disclosure": slots.at("genai-disclosure-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()} else {meta.at("authors",default:())}
  let pitch=12.65pt
  let lead=pitch - 11pt
  let has(x)=x!=none and x!=""
  let flat(body)={set par(first-line-indent:0pt);body}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB",fill:black)
  set par(first-line-indent:(amount:10mm,all:true),leading:lead,spacing:lead,justify:true)
  show link:set text(fill:black)
  block(width:100%,above:0pt,below:2*pitch,sticky:true,align(center,flat(text(size:16pt,weight:"bold",meta.title))))
  if authors.len()>0 {
    let unit-label(u)={let en=u.at("name_en",default:"");if has(en){en}else{u.at("name",default:"")}}
    let units(a)=a.at("affiliation_list",default:()).map(unit-label).filter(has).dedup()
    let all-u=authors.map(units).flatten().dedup()
    let multi=all-u.len()>1
    let corr=authors.any(a=>a.at("corresponding",default:false)==true)
    let byline=authors.map(a=>{
      let ids=units(a).map(u=>str(all-u.position(x=>x==u)+1))
      let mark=if a.at("corresponding",default:false)==true {"*"}else{""}
      let n=if multi{ids.join(",")}else{""}
      [#a.name#if n+mark!="" {super(n+mark)}]
    }).join([, ])
    block(width:100%,above:0pt,below:pitch,sticky:true,align(center,flat(byline)))
    block(width:100%,above:0pt,below:pitch,sticky:true,align(center,flat({
      set text(size:10pt)
      set par(leading:2pt,justify:false)
      let rows=all-u.enumerate().map(((i,u))=>{
        let emails=authors.filter(a=>units(a).at(0,default:none)==u).map(a=>a.at("email",default:"")).filter(has).dedup()
        [#if multi{super(str(i+1))}#u#if emails.len()>0 {linebreak();emails.join(", ")}]
      })
      let loose=authors.filter(a=>units(a).len()==0).map(a=>a.at("email",default:"")).filter(has).dedup()
      if loose.len()>0 {rows.push(loose.join(", "))}
      if corr {rows.push([\*Corresponding Author])}
      rows.join(linebreak())
    })))
  }
  let received=meta.at("received_date",default:"")
  if not blind and has(received){block(width:100%,above:0pt,below:2*pitch,sticky:true,align(center,flat(emph([Received: #received]))))}
  if s("abstract")!=[] {block(above:0pt,below:pitch,flat([*Abstract:* #s("abstract")]))}
  let kws=meta.at("keywords_list",default:()).sorted(key:lower)
  if kws.len()>0 {block(above:0pt,below:2*pitch,flat([*Keywords:* #kws.join(", ")]))}
  let hl(body,sub:false)=block(sticky:true,above:pitch,below:lead,align(left,flat(text(size:11pt,weight:"bold",style:if sub{"italic"}else{"normal"},body))))
  set heading(numbering:(..ns)=>{let n=ns.pos();n.map(str).join(".")+(if n.len()==1{"."}else{""})})
  show heading: it=>hl(context{if it.numbering!=none{box(width:36pt,counter(heading).display(it.numbering))};it.body},sub:it.level>1)
  show raw.where(block:true):set text(font:mono-stack)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:pitch,below:pitch)
  set figure.caption(position:top,separator:[])
  show figure.caption:it=>block(width:100%,above:0pt,below:0pt,sticky:it.kind==table,align(left,flat({
    set par(justify:false)
    strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak();emph(it.body)
  })))
  show figure.where(kind:image):it=>context {
    if it.placement==none {block(above:pitch,below:pitch,it)}
    else {set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set block(above:pitch,below:pitch,breakable:true)
  set table(stroke:(_,y)=>(top:if y==0 {.8pt},bottom:if y==0 {.5pt}),inset:(x:5pt,y:2pt),align:left+top)
  show table:set par(first-line-indent:0pt,justify:false)
  let ruled-table(it)={
    let head=it.children.at(0,default:none)
    if head!=none and head.func()==table.header and not it.children.any(v=>v.func()==table.hline or v.func()==table.footer) {
      align(center,table(columns:it.columns,align:left+top,stroke:none,inset:(x:5pt,y:2pt),table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.footer(table.hline(stroke:.8pt))))
    }else{it}
  }
  show table:t=>{
    if t.children.any(x=>x.func()==table.hline or x.func()==table.vline or x.func()==table.footer or (x.func()==table.header and x.children.any(y=>y.func()==table.hline or y.func()==table.vline))) {t}else{align(center,block(breakable:true,stroke:(bottom:.8pt),t))}
  }
  show figure.where(kind:table): f => {
    let parts=oni-parts(f)
    if parts==none or parts.body.func()!=table {return f}
    let whole=block({
      set par(first-line-indent:0pt,hanging-indent:0pt)
      if parts.above and parts.caption!=none {parts.captions;v(figure.gap,weak:true)}
      align(center,ruled-table(parts.body))
      if not parts.above and parts.caption!=none {v(figure.gap,weak:true);parts.captions}
      if parts.note!=none {block(above:.35em,align(left,text(size:.85em,parts.note)))}
      parts.footnotes
    })
    if f.placement==none {whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  slots.body
  for (k,title) in (("conclusion",[Conclusion]),("suggestions",[Suggestions]),("author-contributions",[Co-Author Contribution]),("acknowledgements",[Acknowledgements]),("genai-disclosure",[Declaration of AI-Generated Content])) {
    if s(k)!=[] and (not blind or k not in ("author-contributions","acknowledgements")) {if k=="conclusion"{let section-content=s(k)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not section-titled{heading(level:1,title)};section-content}else{heading(level:1,title);s(k)}}
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {heading(level:1,[References]);set par(justify:false);render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
}
