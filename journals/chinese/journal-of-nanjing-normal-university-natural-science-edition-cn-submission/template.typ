#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let present(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let geo=(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set page(..geo)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(body,face:zh-serif,fs:9pt,weight:"regular",where:left,gap:3pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:where==left)
    align(where,body)
  })
  let name(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and present(n){n}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if ids.len()>0 and units.len()>1{super(ids.map(n=>str(units.position(u=>u==n)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }
  let orgs(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let e=raw.find(u=>u.name==n and present(u.at("name_en",default:"")))
      let v=if en{if e!=none{e.name_en}}else{n}
      if present(v){out.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    out.join(if en{"; "}else{"；"})
  }
  let front()={
    if present(val("doi")){row([doi: #val("doi")],face:latin-serif,fs:9pt,where:left,gap:16pt)}
    row(meta.title,face:zh-serif,fs:20pt,weight:"bold",where:center,gap:12pt,sticky:true)
    if present(val("subtitle")){row([——#val("subtitle")],face:zh-strong,fs:14pt,where:center,sticky:true,gap:10pt)}
    if authors.len()>0{
      row(authors.map(a=>name(a)).join("，"),face:zh-fangsong,fs:14pt,where:center,sticky:true)
      if units.len()>0{row([（#orgs()）],fs:8pt,where:center,gap:10.5pt)}
    }
    if present(sect("abstract")){row([#strong[［摘要］　]#sect("abstract")])}
    if meta.keywords_list.len()>0{row([#strong[［关键词］　]#meta.keywords_list.join("；")])}
    let codes=()
    for (k,l) in (("clc","［中图分类号］"),("document_code","［文献标志码］"),("article_number","［文章编号］")){
      if present(val(k)){codes.push([#strong(l)#text(font:latin-serif,val(k))])}
    }
    if codes.len()>0{row(codes.join(h(1.5em)))}
    if present(val("title_en")) or present(sect("abstract-en")) or meta.keywords_en_list.len()>0{
      if present(val("title_en")){
        row(val("title_en"),face:latin-serif,fs:14pt,weight:"bold",where:center,gap:10.5pt,sticky:true)
        if authors.len()>0{
          row(authors.map(a=>name(a,en:true)).join("　"),face:latin-serif,fs:11pt,where:center)
          let u=orgs(en:true)
          if present(u){row([( #u )],face:latin-serif,fs:8pt,where:center,gap:10.5pt,weight:"regular")}
        }
      }
      if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif,fs:9pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,fs:9pt)}
    }

  }
  let notes=()
  if not meta.is_blind{
    for (k,l) in (("received_date","收稿日期："),("funding","基金项目："),("corresponding_info","通讯作者："),("author_bio","作者简介："),("contact_address","联系信息：")){
      if present(val(k)){notes.push([#l#val(k)])}
    }
  }
  let note-block()=block(width:100%,{
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    line(length:55%,stroke:.5pt)
    for n in notes{n;parbreak()}
  })
  let body=sect("body")
  let first=if present(body){body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let intro=first!=none and first.body in ([引言],[前言])
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 and intro and n.first()==1{[]}
    else if n.len()>0{(n.first() - (if intro{1}else{0}),..n.slice(1)).map(str).join(".")}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:3pt,below:3pt,sticky:true)
  show heading:set align(left)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:4pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  context{
    front()
    if notes.len()>0{
      let h=measure(note-block(),width:160mm).height
      if h < 70mm{place(bottom,float:true,clearance:5pt,note-block())}
      else{note-block()}
    }
    if present(body){body}
    if present(sect("appendix")){
    let appendix-content = sect("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
    if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
    if present(sect("bibliography")){
      row([［参考文献］],face:zh-strong,fs:12pt,weight:"bold",where:center,sticky:true)
      set par(justify:false)
      render-bib(sect("bibliography"),size:9pt,leading:1.8pt,entry-spacing:1.8pt)
    }
  }
}
