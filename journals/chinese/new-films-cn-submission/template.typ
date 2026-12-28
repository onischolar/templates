#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let au=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let present(x)=x not in (none,"",[],[ ])
  let face=zh-serif
  let headingface=zh-sans
  let row(c,fs:12pt,pitch:18pt,where:left,font:face,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(a=>a.name).filter(present).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  row(meta.title,fs:16pt,pitch:24pt,where:center,weight:"bold",below:12pt)
  if au.len()>0{
    row(au.map(a=>{
      let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
      [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
    }).join("　"),where:center,below:6pt)
    if units.len()>0{row(units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；"),where:center,below:8pt)}
  }
  if present(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  v(12pt)
  set heading(numbering:(..nums)=>{
    let ns=nums.pos()
    if ns.len()==1{numbering("一、",ns.first())}
    else if ns.len()==2{numbering("（一）",ns.last())}
    else if ns.len()==3{numbering("1.",ns.last())}
    else{numbering("（1）",ns.last())}
  })
  show heading:set text(font:headingface,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show quote.where(block:true):q=>block(width:100%,above:6pt,below:6pt,{
    set text(font:zh-fangsong,size:12pt)
    set par(first-line-indent:2em,leading:6pt,spacing:6pt)
    q.body
  })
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
  set figure(gap:6pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  set table(stroke:none,align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show figure.where(kind:image):set block(breakable:true)
  let sources=m("figure_sources").split("\n").map(x=>x.split("=")).filter(x=>x.len()>1 and x.first()!="")
  show figure:f=>context{
    let no=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let key=(if f.kind==table{"表"}else{"图"})+str(no)
    let src=sources.find(x=>x.first()==key)
    if src==none{f}else{
      let notes=row([来源：#src.slice(1).join("=")],fs:10.5pt,pitch:15.75pt)
      if f.kind==image{
        show figure.caption.where(position:bottom):c=>block(width:100%,breakable:true,{c;notes})
        f
      }else{f;notes}
    }
  }
  set math.equation(numbering:"(1)",number-align:end)
  render-endnotes(s("body"))
  if present(s("appendix")){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        render-endnotes(run.join())
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if not blind and present(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  context{
    let all=query(<oni-endnote>)
    for e in slots.bib_entries{if e.target!=none{[#metadata(none)#label(e.target)]}}
    let hand=slots.at("bib_manual", default: none)
    if all.len()>0 or present(hand){
      row([注释及参考文献],where:left,weight:"bold",above:12pt,below:6pt)
      let edits=m("note_text").split("\n").map(x=>x.split("=")).filter(x=>x.len()>1 and x.first()!="")
      for e in all{
        let actual=edits.find(x=>x.first()==str(e.value.n))
        let entry=if actual==none{e.value.body}else{actual.slice(1).join("=")}
        [#grid(columns:(2em,1fr),align:left+top,column-gutter:4pt,circle(e.value.n),entry)#label("oni-endnote-"+str(e.value.n))]
      }
      if present(hand){render-bib(hand,size:12pt,leading:6pt,entry-spacing:6pt)}
    }
  }
  if not blind {
    if present(m("funding")){row([#strong[基金项目：]#m("funding")],above:12pt)}
    if present(m("author_bios")){row([#strong[作者简介：]#m("author_bios")],above:12pt)}
    if present(m("contact_address")){row([#strong[通信地址：]#m("contact_address")])}
    if present(m("contact_phone")){row([#strong[联系电话：]#m("contact_phone")])}
    if present(m("email")){row([#strong[电子邮箱：]#m("email")])}
  }
}
