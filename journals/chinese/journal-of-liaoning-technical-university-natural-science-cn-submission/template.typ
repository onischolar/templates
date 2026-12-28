#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let ok(x)=x not in (none,"",[],[ ])
  let data(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let persons=if meta.is_blind{()}else{meta.authors}
  let institutions=persons.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-list=institutions.map(a=>a.name).filter(ok).dedup()
  let geo=(paper:"a4",margin:(x:20mm,y:20mm),numbering:"1",number-align:bottom+center)
  let width=170mm
  set page(..geo,columns:2)
  set columns(gutter:5.5mm)
  set document(title:meta.title,author:persons.map(a=>a.name))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let item(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,gap:4pt,stick:false)=block(width:100%,sticky:stick,below:gap,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let authors(en:false)=persons.map(a=>{
    let p=a.at("name_en",default:"")
    if en and ok(p){p}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in unit-list).dedup()
    if unit-list.len() > 1 and ids.len() > 0{super(ids.map(n=>str(unit-list.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let units(en:false)={
    let results=()
    for (i,u) in unit-list.enumerate(){
      let a=institutions.find(x=>x.name==u and ok(x.at("name_en",default:"")))
      let value=if en{if a!=none{a.name_en}}else{u}
      if ok(value){results.push(if unit-list.len() > 1{[#(i+1). #value]}else{value})}
    }
    results.join(if en{"; "}else{"；"})
  }
  let front()={
    item(meta.title,size:22pt,pos:center,gap:10pt,stick:true)
    if persons.len() > 0{
      item(authors(),font:zh-kai,pos:center,stick:true)
      if ok(units()){item([（#units()）],size:9pt,pos:center,stick:ok(slot("abstract")),gap:7pt)}
    }
    if ok(slot("abstract")){item([#strong[摘　要：]#slot("abstract")],size:9pt,stick:meta.keywords_list.len() > 0)}
    if meta.keywords_list.len() > 0{item([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
    let codes=()
    for (k,l) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")){if ok(data(k)){codes.push([#strong[#l]#data(k)])}}
    if codes.len() > 0{item(codes.join(h(1.5em)),size:9pt,gap:8pt)}
    if ok(data("title_en")) or ok(slot("abstract-en")) or meta.keywords_en_list.len() > 0{
      if ok(data("title_en")){item(data("title_en"),font:latin-serif,size:16pt,pos:center,gap:7pt,stick:true)}
      if persons.len() > 0{
        item(authors(en:true),font:latin-serif,weight:"bold",pos:center,stick:true)
        if ok(units(en:true)){item([( #units(en:true) )],font:latin-serif,weight:"bold",pos:center,stick:ok(slot("abstract-en")))}
      }
      if ok(slot("abstract-en")){item([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,stick:meta.keywords_en_list.len() > 0)}
      if meta.keywords_en_list.len() > 0{item([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,gap:8pt)}
    }
  }
  let note-data=if meta.is_blind{()}else{
    (("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")).filter(x=>ok(data(x.first())))
  }
  let front-notes()=block(width:100%,{
    line(length:35%,stroke:.5pt)
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    for (k,l) in note-data{[#strong[#l]#data(k)];parbreak()}
  })
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:7pt,below:5pt,sticky:true)
  show heading:set align(left)
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[引言]):it=>[0 #it.body]
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  let main()={
    if ok(slot("body")){slot("body")}
    if ok(slot("appendix")){
    let appendix-content = slot("appendix")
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
    if not meta.is_blind and ok(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
    if ok(slot("bibliography")){
      item([参考文献（References）：],font:zh-strong,size:10.5pt,stick:true)
      {set par(justify:false);render-bib(slot("bibliography"),size:7.5pt,leading:4pt,entry-spacing:4pt)}
    }
  }
  context{
    let front-h=measure(block(width:width,front()),width:width).height
    let note-h=if note-data.len() > 0{measure(front-notes(),width:(width - 5.5mm)/2).height}else{0pt}
    if ok(slot("body")) and front-h+note-h+65pt < 255mm{
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
      if note-data.len() > 0{place(bottom,float:true,clearance:7pt,front-notes())}
      main()
    }else{
      set page(..geo,columns:1)
      if note-data.len() > 0 and note-h < 55mm{place(bottom,float:true,clearance:8pt,front-notes())}
      front()
      if note-data.len() > 0 and note-h >= 55mm{front-notes()}
      if ok(slot("body")){set page(..geo,columns:2);main()}else{main()}
    }
  }
}
