#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let allunits=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=allunits.dedup(key:u=>u.name)
  let enunit(u)=allunits.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en {a.name_en}else{a.name}#if (ids.len()>0) or a.at("corresponding",default:false) {
      super([#if ids.len()>0 {ids.join(",")}#if a.at("corresponding",default:false) {"*"}])
    }]
  }).join(if en {[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #[#(i+1). ]#if en {enunit(u).name_en}else{u.name}
  ]).join(if en {[; ]}else{[；]})
  let row(c,size:10.5pt,font:zh-serif,pos:left,above:2pt,below:2pt,bold:false,inset:0pt)=block(
    width:100%,above:above,below:below,inset:(x:inset),{
      set par(first-line-indent:0pt,leading:calc.max(3pt,14pt-size),justify:pos==left)
      align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
    }
  )
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(left:56.7pt,right:56.7pt,top:45.35pt,bottom:39.7pt),
    header:context {
      let pg=counter(page).get().first()
      if pg>1 {
        if calc.even(pg) and has(g("short_title")) {align(right,text(g("short_title"),font:zh-serif,size:9pt))}
        line(length:100%,stroke:.4pt)
      }
    },
    footer:context {
      let pg=counter(page).get().first()
      align(if calc.odd(pg) {right}else{left},text(font:zh-serif,size:10.5pt,[— #pg —]))
    })
  set page(..frame,columns:2)
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.2pt,spacing:5.2pt,justify:true)
  show footnote.entry:set text(size:7.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
  let notes=if named {
    (
      if has(g("received_date")) or has(g("revised_date")) {
        [#if has(g("received_date")) [收稿日期：#g("received_date")]#if has(g("received_date")) and has(g("revised_date")) [；]#if has(g("revised_date")) [修回日期：#g("revised_date")]]},
      if has(g("funding")) {[基金项目：#g("funding")]},
      if has(g("funding_en")) {[Funding: #g("funding_en")]},
      if has(g("patent")) {[已申请专利：#g("patent")]},
    ).filter(has)
  }else{()}
  let front=block(width:100%,{
    row(meta.title,font:zh-strong,size:18pt,pos:center,above:6pt,below:12pt)
    if authors.len()>0 {row(names(),font:zh-fangsong,size:12pt,pos:center,below:6pt)}
    if units.len()>0 {row([（#addresses()）],size:9pt,pos:center,below:10pt)}
    if has(s("abstract")) {row([#text(font:zh-strong)[摘要：]#s("abstract")],font:zh-kai,size:10.5pt,inset:21pt)}
    if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:10.5pt,inset:21pt)}
  })
  context {
    if measure(front,width:481.9pt).height>650pt {set page(..frame,columns:1);front}
    else {place(top,scope:"parent",float:true,clearance:8pt,front)}
  }
  if notes.len()>0 {footnote(numbering:_=>"",notes.join(linebreak()));counter(footnote).update(0)}
  set heading(numbering:(n,..rest)=>numbering("1.1",n - 1,..rest.pos()))
  show heading:it=>block(width:100%,sticky:true,above:if it.level==1 {8pt}else{5pt},below:6.5pt,{
    set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt,justify:true)
    let mark=if it.numbering!=none {context [#counter(heading).display(it.numbering)#h(.6em)]}else{[]}
    text(font:if it.level==1 {zh-strong}else{zh-serif},size:if it.level==1 {12pt}else{10.5pt},weight:if it.level==1 {"bold"}else{"regular"},[#mark#it.body])
  })
  show figure:set block(above:6pt,below:6pt)
  show figure.where(scope:"parent"):f=>{f;place.flush()}
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")) {s("body")}
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    align(center,text(font:zh-strong,size:12pt)[参 考 文 献])
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if (tr.len()>0 or overrides.len()>0) and slots.bib_entries.len()>0 {
      let entries=slots.bib_entries.map(e=>{
        let o=overrides.find(x=>x.first()==e.key)
        let v=tr.find(x=>x.first()==e.key)
        if o!=none {e.insert("body",if e.label==none {[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        if e.lang=="zh" and v!=none {e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:7.5pt)
      render-bib(s("bib_manual"),size:7.5pt,leading:5.5pt)
      oni-bib-default(entries:entries,leading:5.5pt)
    }else{render-bib(s("bibliography"),size:7.5pt,leading:5.5pt)}
  }
  if named and has(g("author_bio")) {
    for bio in g("author_bio").split("\n").filter(has) {row([作者简介：#bio],font:zh-kai,size:9pt,above:3pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    let tail=block(width:100%,{
      if has(g("title_en")) {row(g("title_en"),font:latin-serif,size:10.5pt,bold:true,pos:center,above:6pt,below:5pt)}
      if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),font:latin-serif,size:10.5pt,pos:center)}
      if units.any(u=>enunit(u)!=none) {row([(#addresses(en:true))],font:latin-serif,size:9pt,pos:center,below:5pt)}
      if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
    })
    context {
      if measure(tail,width:481.9pt).height>650pt {set page(..frame,columns:1);tail}
      else {place(bottom,scope:"parent",float:true,clearance:8pt,tail);place.flush()}
    }
  }
  if has(s("appendix")) {
    set page(..frame,columns:1,margin:(left:56.7pt,right:56.7pt,top:79.4pt,bottom:56.7pt))
    let ap=s("appendix")
    let xs=ap.fields().at("children",default:(ap,))
    let is-head(c)=c.func()==heading and c.fields().at("level",default:c.fields().at("depth",default:1))==1
    let first=xs.position(is-head)
    let k=counter("aeps-appendix")
    let restart()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let appnum(n)=numbering("A1",calc.max(1,k.get().first()),n)
    restart()
    counter(heading).update(0)
    set heading(numbering:(n,..rest)=>numbering("A1.1",calc.max(1,k.get().first()),..rest.pos()))
    show figure.where(kind:image):set figure(numbering:appnum)
    show figure.where(kind:table):set figure(numbering:appnum)
    set math.equation(numbering:n=>"("+appnum(n)+")")
    let aphead(c)=block(width:100%,above:8pt,below:8pt,sticky:true,
      align(center,text(font:zh-strong,size:14pt,c)))
    show heading.where(level:1):h=>{
      k.step()
      restart()
      context {
        let name=[附录 #k.display("A")]
        aphead(if h.body in ([],[附录]) {name}else{[#name#h.body]})
      }
    }
    if first==none {aphead([附录 A]);ap}
    else {
      let prefix=xs.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context" {prefix.pop()}
      xs.at(first)
      prefix.join()
      xs.slice(first + 1).join()
    }
  }
  if has(s("other")) {s("other")}
}
