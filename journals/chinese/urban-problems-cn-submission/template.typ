#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let au=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let good(x)=x not in (none,"",[],[ ])
  let row(c,fs:10.5pt,pitch:23.4pt,font:zh-serif,weight:"regular",above:0pt,below:0pt,edge:left,justify: false)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:justify)
    align(edge,c)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),header-ascent:30%,footer-descent:20%,header:{
    row([城市问题 投稿],fs:9pt,pitch:12pt,edge:center)
    line(length:100%,stroke:.5pt)
  },footer:context{row(str(counter(page).get().first()),fs:9pt,pitch:12pt,font:latin-serif,edge:center)})
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:12.9pt,spacing:12.9pt)
  let bios=au.map(a=>{
    let u=a.affiliation_list.map(v=>v.name).filter(good).dedup().join("；")
    if good(u){[#a.name：#u]}
  }).filter(good).join("；")
  let corr=au.filter(a=>a.at("corresponding",default:false))
  let note-panel={
    if good(m("author_bios")){row([#text(font:zh-kai)[[作者简介]] #m("author_bios")],fs:9pt,pitch:18.35pt)}
    else if good(bios){row([#text(font:zh-kai)[[作者简介]] #bios],fs:9pt,pitch:18.35pt)}
    if good(m("funding")){row([#text(font:zh-kai)[[基金项目]] #m("funding")],fs:9pt,pitch:18.35pt)}
    if good(m("received_date")){row([#text(font:zh-kai)[[收稿日期]] #m("received_date")],fs:9pt,pitch:18.35pt)}
    if good(m("revised_date")){row([#text(font:zh-kai)[[修回日期]] #m("revised_date")],fs:9pt,pitch:18.35pt)}
  }
  set footnote.entry(separator:line(length:100%,stroke:.5pt),gap:1pt,clearance:12pt)
  v(17pt)
  row(meta.title,fs:22pt,pitch:31.2pt,font:zh-sans,below:15pt)
  if good(m("subtitle")){row(m("subtitle"),fs:16pt,pitch:23.4pt,font:zh-sans,below:13pt)}
  if au.len()>0{
    row(au.map(a=>{
      let name=if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
      [#name#if a.at("corresponding",default:false){super("*")}]
    }).join("　"),fs:14pt,pitch:23.4pt,font:zh-fangsong,below:26pt)
  }
  if not blind and good(note-panel){
    context{
      if measure(note-panel,width:415.3pt).height < 350pt{footnote(numbering:_=>[],note-panel)}
      else{note-panel}
    }
  }
  if good(s("abstract")){row([#text(font:zh-kai)[[摘要]] #s("abstract")],justify:true)}
  if meta.keywords_list.len()>0{row([#text(font:zh-kai,size:10.5pt)[[关键词]] #meta.keywords_list.join("; ")],fs:9pt,pitch:14.3pt,above:10pt)}
  if good(m("clc")) or good(m("document_code")){row([#if good(m("clc")){[#text(font:zh-kai)[[中图分类号]] #m("clc")]}#if good(m("document_code")){[　　#text(font:zh-kai)[[文献标识码]] #m("document_code")]}],pitch:14.3pt)}
  let has-body=good(s("body")) or good(s("abstract-en")) or good(s("appendix")) or good(s("bibliography")) or slots.bib_entries.len()>0
  set page(columns:if has-body{2}else{1})
  set columns(gutter:21.35pt)
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1{numbering("一",n.first())}else if n.len()==2{numbering("1.1",..n)}else if n.len()==3{numbering("（1）",n.last())}else{numbering("（a）",n.last())}
  })
  show heading:set block(sticky:true,above:10pt,below:9pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  let circles="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳㉑㉒㉓㉔㉕㉖㉗㉘㉙㉚㉛㉜㉝㉞㉟㊱㊲㊳㊴㊵㊶㊷㊸㊹㊺㊻㊼㊽㊾㊿".clusters()
  let circle(n)=if n<=circles.len(){circles.at(n - 1)}else{box(width:1.45em,height:1.45em,stroke:.4pt,radius:100%,align(center+horizon,text(size:.75em,str(n))))}
  let flatten-note(c)={
    if c.func()==footnote{flatten-note(c.body)}
    else if c.func()==[].func(){c.children.map(flatten-note).join()}
    else if c.func()==strong{strong(flatten-note(c.body))}
    else if c.func()==emph{emph(flatten-note(c.body))}
    else if c.func()==link{link(c.dest,flatten-note(c.body))}
    else{c}
  }
  let mark(f)={
    counter("oni-endnote").step()
    context{
      let n=counter("oni-endnote").get().first()
      super(link(label("oni-endnote-"+str(n)),circle(n)))
      [#metadata((n:n,body:flatten-note(f.body))) <oni-endnote>]
    }
  }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{link(c.dest,render-endnotes(c.body))}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  set table(stroke:none,align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:2.4pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  render-endnotes(s("body"))
  if good(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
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
    render-endnotes(app)
  }
  if not blind and good(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if good(m("title_en")){row(m("title_en"),font:latin-serif,weight:"bold",above:15.6pt)}
  if good(s("abstract-en")){row([#strong[[Abstract]] #render-endnotes(s("abstract-en"))],font:latin-serif,justify:true)}
  if meta.keywords_en_list.len()>0{row([#strong[[Key words]] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  context{
    let notes=query(<oni-endnote>)
    if notes.len()>0{
      row([注释],font:zh-kai,weight:"bold",above:10pt)
      for e in notes{
        [#row([#circle(e.value.n)#e.value.body],fs:9pt,pitch:15.6pt,font:zh-kai)#label("oni-endnote-"+str(e.value.n))]
      }
    }
  }
  if good(s("bibliography")) or slots.bib_entries.len()>0{
    block(width:100%,sticky:true,above:10pt,below:10pt,row([参考文献],font:zh-kai,weight:"bold",pitch:15.6pt))
    let hand=slots.at("bib_manual", default: none)
    let edits=m("references_edited").split("\n").map(t=>t.split("=")).filter(t=>t.len()>1 and t.first()!="")
    if slots.bib_entries.len()>0{
      for e in slots.bib_entries{
        let edit=edits.find(v=>v.first()==e.key)
        let item=grid(columns:(1.8em,1fr),align:left+top,column-gutter:.3em,
          if e.label!=none{e.label}else{[]},
          [#if edit==none{e.body}else{edit.slice(1).join("=")}#if e.target!=none{label(e.target)}])
        set text(size:9pt)
        set par(justify:false,first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
        context{block(breakable:measure(item,width:197pt).height>140mm,item)}
      }
      if good(hand){render-bib(hand,size:9pt,leading:6.6pt,entry-spacing:6.6pt)}
    }else{render-bib(s("bibliography"),size:9pt,leading:6.6pt,entry-spacing:6.6pt)}
  }
  if not blind{
    let contacts=au.filter(a=>good(a.at("email",default:none)))
    if contacts.len()>0 or good(m("contact_info")) or corr.len()>0{
      row([作者信息],above:18pt,font:zh-sans)
      for a in contacts{row([#a.name 联系邮箱：#a.email])}
      if corr.len()>0{row([通讯作者：#corr.map(a=>a.name).join("、")])}
      if good(m("contact_info")){row(m("contact_info"))}
    }
  }
}
