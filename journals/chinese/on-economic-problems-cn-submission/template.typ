#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let unit-list=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=unit-list.dedup(key:u=>u.name)
  let en-unit(u)=unit-list.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if units.len()>1 and ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let addr(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(left:59.6pt,right:59.6pt,top:76pt,bottom:78pt),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,size:10.29pt,top-edge:10.29pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:5.46pt,spacing:5.46pt,justify:true)
  let row(c,fs:8.82pt,face:zh-serif,where:left,gap:1.5pt,pitch:14.25pt,weight:"regular",indent:0pt)=if has(c){
    block(width:100%,above:gap,below:gap,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:(amount:indent,all:true),leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let front={
    row(meta.title,fs:23.52pt,face:zh-strong,weight:"bold",where:center,gap:5pt,pitch:29pt)
    if has(g("subtitle")){row([——#g("subtitle")],fs:15.68pt,where:center,gap:5pt,pitch:21pt)}
    if has(names()){row(names(),fs:13.72pt,face:zh-kai,where:center,gap:4pt,pitch:19pt)}
    if has(addr()){row([（#addr()）],where:center)}
    if has(s("abstract")){row([#text(font:zh-strong)[摘　要：]#s("abstract")],indent:2em)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#text(font:zh-kai,meta.keywords_list.join("；"))],indent:2em)}
    if has(g("classification")) or has(g("document_code")){
      row([
        #if has(g("classification")){[#text(font:zh-strong)[中图分类号：]#g("classification")　]}
        #if has(g("document_code")){[#text(font:zh-strong)[文献标识码：]#g("document_code")]}
      ],indent:2em)
    }
  }
  let front-note=not meta.is_blind and (has(g("funding")) or has(g("author_profile")))
  let foot={
    if front-note{
      line(length:22%,stroke:.5pt)
      if has(g("funding")){row([#text(font:zh-strong)[基金项目：]#g("funding")],face:zh-kai)}
      if has(g("author_profile")){row([#text(font:zh-strong)[作者简介：]#g("author_profile")],face:zh-kai)}
    }
  }
  context{
    let w=476.08pt
    if measure(front,width:w).height+measure(foot,width:w).height > 595pt{
      set page(..frame,columns:1)
      if front-note and measure(foot,width:w).height < 160pt{place(bottom,float:true,clearance:5.46pt,foot);front}else{front;foot}
    }else{
      place(top,scope:"parent",float:true,clearance:5.46pt,front)
      if front-note{place(bottom,scope:"parent",float:true,clearance:5.46pt,foot)}
    }
  }
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:8.82pt,top-edge:8.82pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.43pt,spacing:5.43pt)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("(1)",n.last())}
    else{numbering("a.",n.last())}
  })
  show heading:set text(font:zh-strong,size:10.29pt,top-edge:10.29pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:5.46pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:5.46pt)
  show heading.where(level:1):set block(above:5.46pt,below:5.46pt,sticky:true,inset:(left:2em))
  show heading.where(level:2):set block(above:5.46pt,below:5.46pt,sticky:true,inset:(left:2em))
  show heading.where(level:2):set text(font:zh-kai)
  show heading.where(level:3):set text(font:zh-serif)
  show heading.where(level:3):h=>[#if h.numbering!=none{numbering(h.numbering,..counter(heading).get())} #h.body。]
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8.82pt,top-edge:8.82pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.43pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:5.46pt,below:5.46pt)
  set table(align:left+top)
  show table.cell:set text(size:8.82pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.43pt,spacing:5.43pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  oni-run-in-headings(s("body"),levels:(3,))
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],fs:10.29pt,pitch:15.75pt)}
  if has(s("appendix")){
    let appendix-content = s("appendix")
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
  if has(s("bib_manual")) or has(s("bibliography")){
    block(width:100%,above:5.46pt,below:4pt,sticky:true,text(font:zh-strong,size:8.82pt)[参考文献：])
    render-bib(s("bibliography"),size:8.82pt,leading:5.43pt,hanging-indent:1.5em)
  }
  let end={
    if has(g("title_en")){row(g("title_en"),fs:10.29pt,face:latin-serif,weight:"bold",where:center,pitch:14.7pt)}
    if has(g("subtitle_en")){row([—#g("subtitle_en")],fs:10.29pt,face:latin-serif,weight:"bold",where:center,pitch:14.7pt)}
    if has(names(en:true)){row(names(en:true),fs:10.29pt,face:latin-serif,where:center,pitch:14.7pt)}
    if has(addr(en:true)){row([(#addr(en:true))],fs:10.29pt,face:latin-serif,where:center,pitch:14.7pt)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],fs:10.29pt,face:latin-serif,pitch:14.7pt,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.29pt,face:latin-serif,pitch:14.7pt,indent:2em)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or has(names(en:true)) or meta.keywords_en_list.len()>0{
    context{
      if measure(end,width:476.08pt).height > 550pt{set page(..frame,columns:1);end}
      else{place(bottom,scope:"parent",float:true,clearance:12pt,end)}
    }
  }
  if not meta.is_blind and authors.len()>0{
    pagebreak(weak:true)
    set page(..frame,columns:1)
    row([作者信息],fs:16pt,face:zh-strong,where:center,gap:10pt,pitch:24pt)
    for a in authors{
      row([#strong[姓名：]#a.name],fs:11pt,pitch:17pt)
      let au=a.affiliation_list.filter(u=>has(u.name)).map(u=>u.name).join("；")
      if has(au){row([#strong[单位：]#au],fs:11pt,pitch:17pt)}
      if has(a.at("email",default:"")){row([#strong[电子邮箱：]#a.email],fs:11pt,pitch:17pt)}
      v(5pt)
    }
    if has(g("author_profile")){row([#strong[职称、学历、研究方向：]#g("author_profile")],fs:11pt,pitch:17pt)}
    if has(g("contact_address")){row([#strong[通讯地址及邮编：]#g("contact_address")],fs:11pt,pitch:17pt)}
    if has(g("contact_phone")){row([#strong[联系电话：]#g("contact_phone")],fs:11pt,pitch:17pt)}
  }
}
