#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind:image): set block(above:15.85pt,below:15.85pt)
  show figure.where(kind:image): set place(clearance:15.85pt)
  show:oni-academic-defaults
  let body-font=latin-serif.slice(0,2)+zh-serif
  let sans=latin-serif.slice(0,2)+zh-sans
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let field(k)=meta.at(k,default:none)
  let ok(v)=v!=none and v!=""
  let pitch=15.85pt
  let fn-band=(("收稿日期：","received_date"),("基金项目：","funding"),("作者简介：","author_biography"))
    .filter(((_,k))=>named and ok(field(k)))
  let ty(body,sz:10.5pt,font:body-font,g:pitch,indent:0pt,lang:"zh",weight:"regular",just:false)={
    set text(font:font,lang:lang,size:sz,weight:weight,top-edge:sz,bottom-edge:0pt)
    set par(leading:g - sz,spacing:g - sz,first-line-indent:(amount:indent,all:true),justify:just)
    body
  }
  let label-row(title,data,size:9pt,font:body-font)=if ok(data) {
    block(width:100%,ty([#text(font:if font==latin-serif {latin-serif}else{sans},weight:"bold",title)#data],sz:size,font:font))
  }
  let center-row(content,top:0pt,bottom:5pt)=block(width:100%,sticky:true,above:top,below:bottom,align(center,content))
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let uni=all-units.map(x=>x.name).filter(ok).dedup()
  let match-en(n)={
    let v=all-units.find(u=>u.name==n and ok(u.at("name_en",default:none)))
    if v!=none {v.name_en}
  }
  let byline(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>ok(a.at(k,default:none)))
    let vv=uni.filter(n=>not en or ok(match-en(n)))
    if aa.len()>0 {
      center-row(ty(aa.map(a=>{
        let ns=a.affiliation_list.map(u=>u.name).filter(x=>x in vv).dedup().map(u=>str(uni.position(n=>n==u)+1))
        [#a.at(k)#if uni.len()>1 and ns.len()>0 {super(ns.join(","))}]
      }).join(if en {", "}else{"，"}),sz:if en {10.5pt}else{12pt},font:if en {latin-serif}else{fang},lang:if en {"en"}else{"zh"}),top:4pt)
    }
    if vv.len()>0 {
      let lin=vv.map(u=>[#if uni.len()>1 {[#(uni.position(x=>x==u)+1). ]}#if en {match-en(u)}else{u}])
      center-row(ty(if en {[(#lin.join("; "))]}else{[（#lin.join("；")）]},sz:9pt,font:if en {latin-serif}else{body-font},lang:if en {"en"}else{"zh"}),bottom:10pt)
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set columns(gutter:17.8pt)
  set page(columns:2,paper:"a4",margin:(x:20mm,y:25.4mm),header-ascent:0pt,footer:none,header:context {
    let first=here().page()==1
    let cn=ty(text(tracking:1.7pt,[北京工业大学学报]),sz:9pt)
    let en=ty([JOURNAL OF BEIJING UNIVERSITY OF TECHNOLOGY],sz:9pt,font:latin-serif,g:10pt)
    let fol=ty(str(here().page()),sz:if first {9pt}else{7.5pt},font:latin-serif)
    let pos=if first {69.6pt}else{113.4pt}
    let row(t)=grid(columns:(pos,1fr,auto,1fr,pos),align:(left,left,center,right,right),[],[],t,fol,[])
    if first {
      align(bottom,grid(columns:(100%,),rows:(13pt,11pt,4pt,1.5pt),row-gutter:0pt,
        align(center,cn),row(en),[],block(width:100%,height:1.5pt,stroke:(top:.75pt,bottom:.75pt))))
    }else{
      align(bottom,pad(bottom:11.5pt,grid(columns:(100%,),rows:(13.5pt,2.5pt,.75pt),row-gutter:0pt,
        row(cn),[],block(width:100%,height:.75pt,stroke:(bottom:.75pt)))))
    }
  })
  set footnote.entry(indent:0pt,separator:line(length:90pt,stroke:.45pt))
  show footnote.entry:set text(font:body-font,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:6.85pt,spacing:6.85pt,first-line-indent:0pt)
  let is-intro(i)=i.func()==heading and i.at("depth",default:1)==1 and i.body==[引言]
  let body=slots.body
  let nodes=body.at("children",default:(body,))
  let first=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1)
  let intro=first!=none and is-intro(nodes.at(first))
  set heading(numbering:(..n)=>{
    let xs=n.pos()
    let offset=if intro {1}else{0}
    let k=xs.first() - offset
    if k>0 {((k,)+xs.slice(1)).map(str).join(".")}
  })
  show heading:set block(sticky:true,above:5pt,below:4pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(font:sans,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:sans,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:body-font,size:10.5pt,weight:"regular")
  show heading.where(level:4):set text(font:body-font,size:10.5pt,weight:"regular")
  set table(stroke:none,align:center,inset:(x:3pt,y:2pt))
  show table:set text(font:body-font,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(leading:6.85pt,spacing:6.85pt,first-line-indent:0pt)
  show table:t=>{
    let hd=t.children.first()
    if hd.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
      table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:cap=>block(width:100%,sticky:cap.kind==table,align(center,{
    let tab=cap.kind==table
    let pieces=cap.body.at("children",default:(cap.body,))
    let cut=pieces.position(x=>x.func()==linebreak or x.func()==parbreak)
    let zh=if cut==none {cap.body}else{pieces.slice(0,cut).join()}
    let n=if cap.numbering!=none {context cap.counter.display(cap.numbering)}
    ty([#if n!=none {[#cap.supplement#n#h(9pt)]}#zh],sz:9pt,font:if tab {sans}else{body-font},weight:if tab {"bold"}else{"regular"})
    if cut!=none and cut + 1 < pieces.len() {
      linebreak()
      ty([#if n!=none {[#(if tab {"Table "}else{"Fig."})#n#h(9pt)]}#pieces.slice(cut + 1).join()],sz:9pt,font:latin-serif,lang:"en")
    }
  }))
  place(top,scope:"parent",float:true,clearance:5pt,{
  v(38.5pt,weak:false)
  center-row(ty(meta.title,sz:22pt,font:sans,g:30pt,weight:"bold"),bottom:9pt)
  byline()
  pad(x:23pt,{
    label-row([摘#h(9pt)要：],slots.at("abstract",default:none))
    if meta.keywords_list.len()>0 {label-row([关键词：],meta.keywords_list.join("；"))}
    let info=(("中图分类号：","clc"),("文献标识码：","document_code"),("文章编号：","article_id"))
      .filter(((_,k))=>ok(field(k)) and (named or k!="article_id")).map(((a,k))=>[#text(font:sans,weight:"bold",a)#field(k)])
    if info.len()>0 {block(width:100%,ty(info.join(h(21pt)),sz:9pt))}
  })
  if ok(field("title_en")) {center-row(ty(field("title_en"),sz:16pt,font:latin-serif,g:23pt,weight:"bold",lang:"en"),top:11pt)}
  if ok(field("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {byline(en:true)}
  pad(x:23pt,{
    label-row([Abstract: ],slots.at("abstract-en",default:none),font:latin-serif,size:10.5pt)
    if meta.keywords_en_list.len()>0 {label-row([Key words: ],meta.keywords_en_list.join("; "),font:latin-serif,size:10.5pt)}
  })
  })
  if fn-band.len()>0 {
    block(height:0pt,above:0pt,below:0pt,footnote(numbering:_=>[],fn-band.map(((a,k))=>[#strong(a)#field(k)]).join(linebreak())))
    counter(footnote).update(0)
  }
  {
    show:ty.with(indent:21pt,just:true)
    body
    if named and "acknowledgements" in slots {label-row([致谢：],slots.acknowledgements,size:10.5pt)}
    if ok(field("ai_use")) {label-row([人工智能工具使用声明：],field("ai_use"),size:10.5pt)}
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:8pt,below:5pt,ty([参考文献：],font:sans,weight:"bold"))
      set text(font:body-font,size:9pt,top-edge:9pt,bottom-edge:0pt)
      ({render-bib(slots.at("bib_manual",default:none), leading:6.85pt, entry-spacing:6.85pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:6.85pt,entry-spacing:6.85pt)}})
    }
    if "appendix" in slots {
      let app-label = [附录]
      let app = slots.appendix
      let app-number(..args) = {
        let ns = args.pos()
        if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
      }
      let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
      set heading(numbering: app-number, supplement: app-label)
      counter(heading).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      show heading.where(level: 1): h => {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        h
      }
      show figure.where(kind: image): set figure(numbering: app-item-number)
      show figure.where(kind: table): set figure(numbering: app-item-number)
      show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
      let children = app.at("children", default: (app,))
      if not children.any(h => h.func() == heading and h.depth == 1) {
        heading(numbering: none, [#app-label A])
        counter(heading).update(1)
      }
      app
    }
  }
}
