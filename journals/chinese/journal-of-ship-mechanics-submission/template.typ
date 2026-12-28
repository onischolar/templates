#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let song=latin-serif+zh-serif
  let hei=zh-strong
  let english=m("manuscript_language")=="en"
  let fang=zh-fangsong
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:25mm,y:28.5mm),header:none,footer:none,numbering:none)
  set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:6.5pt,spacing:6.5pt,first-line-indent:(amount:21pt,all:true),justify:true)
  let units(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if key=="affiliation"{"name"}else{"name_en"},default:""))
  let all=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let corr=people.find(a=>a.at("corresponding",default:false)==true)
  let has-contact=not blind and (m("correspondence_address")!="" or m("correspondence_phone")!="")
  let centerline(c,font:song,size:10.5pt,leading:3pt,weight:"regular")=block(width:100%,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(center,text(c,font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt))
  })
  let author-lines(english:false)={
    let key=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(key,default:"")!="")
    if valid.len()>0{
      centerline(valid.map(a=>{
        let nums=units(a,"affiliation").dedup().map(u=>all.position(x=>x==u)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(key)#if nums.len()>0{super([#nums.join(",")])}]
      }).join(if english{", "}else{"，"}),font:if english{latin-serif}else{fang},size:12pt)
      let rows=all.enumerate().map(((i,u))=>{
        let translated=people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")
        let value=if english{translated}else{u}
        if value not in (none,""){[#(i+1). #value]}
      }).filter(x=>x!=none)
      if rows.len()>0{v(3pt);centerline([(#rows.join(if english{"; "}else{[；#linebreak()]}))],font:if english{latin-serif}else{song},size:9pt)}
    }
  }
  let item(lead,c,font:song)=block(width:100%,above:3pt,below:0pt,{
    set text(font:font,size:9pt,top-edge:9pt)
    set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
    [#text(font:if font==song{hei}else{latin-serif},weight:"bold",lead)#c]
  })
  let front-zh(tail:false)={
    let title=if tail{m("title_zh")}else{meta.title}
    if title!=""{centerline(title,font:hei,size:18pt,leading:2pt,weight:"bold")}
    if not tail and people.len()>0{v(7.5pt);author-lines()}
    if s("abstract")!=[]{v(8pt);item([摘要：],s("abstract"),font:song)}
    if meta.keywords_list.len()>0{item([关键词：],meta.keywords_list.join("；"),font:song)}
    if not tail and (m("clc")!="" or m("doc_code")!="" or (not blind and m("doi")!="")){
      item([],[#if m("clc")!=""{[#text(font:hei,weight:"bold")[中图分类号：]#m("clc")　]}
        #if m("doc_code")!=""{[#text(font:hei,weight:"bold")[文献标识码：]#m("doc_code")　]}
        #if (not blind and m("doi")!=""){[#strong[doi: ]#m("doi")]}],font:song)
    }
  }
  let front-en(main:false)={
    let title=if main{meta.title}else{m("title_en")}
    if title!=""{if not main{v(14pt)};centerline(title,font:latin-serif,size:16pt,leading:4pt,weight:"bold")}
    if people.any(a=>a.at("name_en",default:"")!=""){v(7.5pt);author-lines(english:true)}
    if s("abstract-en")!=[]{v(4pt);item([Abstract: ],s("abstract-en"),font:latin-serif)}
    if meta.keywords_en_list.len()>0{item([Key words: ],meta.keywords_en_list.join("; "),font:latin-serif)}
    v(10pt)
  }
  let notes=if blind{()}else{
    let declared=s("author-bio")
    let bios=people.filter(a=>a.at("biography",default:"")!="" or a.at("email",default:"")!="")
    (
      if s("funding")!=[]{if english{[Funding: #s("funding")]}else{[基金项目：#s("funding")]}},
      if declared!=[]{if english{[Author biographies: #declared]}else{[作者简介：#declared]}}
      else if bios.len()>0{
        let names=bios.map(a=>{
          let k=if english{"name_en"}else{"name"}
          [#a.at(k,default:a.name) #a.at("biography",default:"") #if a==corr{if english{[(Corresponding author)]}else{[（通讯作者）]}}#if a.at("email",default:"")!=""{[，E-mail: #link("mailto:"+a.email)]}]
        })
        [#if english{[Author biographies: ]}else{[作者简介：]}#names.join(parbreak())]
      },
      if has-contact{[
        #if m("correspondence_address")!=""{[#if english{[Address: ]}else{[收件地址：]}#m("correspondence_address")　]}
        #if m("correspondence_phone")!=""{[#if english{[Tel.: ]}else{[电话：]}#m("correspondence_phone")]}
      ]},
    ).filter(x=>x!=none)
  }
  if notes.len()>0{
    place(bottom,float:true,clearance:7pt,block(width:100%,{
      set text(size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      notes.join(parbreak())
    }))
  }
  if english{front-en(main:true)}else{front-zh();front-en()}
  let nodes=slots.body.at("children",default:(slots.body,))
  let first=nodes.find(x=>x.func()==heading and x.depth==1)
  let zero=first!=none and repr(first.body).match(regex("引\\s*言|前言|[Ii]ntroduction"))!=none
  set heading(numbering:(..xs)=>{
    let ns=xs.pos()
    (str(ns.first()-(if zero{1}else{0})),..ns.slice(1).map(str)).join(".")
  })
  show heading:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
  show heading:set block(sticky:true,above:7.5pt,below:7.5pt)
  show heading.where(level:1):set text(font:hei,size:14pt,top-edge:14pt,weight:"bold")
  show heading.where(level:2):set text(font:hei,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:hei,size:10.5pt,weight:"bold")
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{37,}"):x=>x.text.clusters().chunks(10).map(v=>v.join()).join(sym.zws);l}
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:song,size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):c=>block(sticky:true,c)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):x=>if x.body.func()==align{x}else{
        context centerline([Fig.#if c.numbering!=none{c.counter.display(c.numbering)} #x.body],font:latin-serif,size:9pt)
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cap=if bilingual{table.cell(colspan:hdr.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context centerline([Tab.#f.caption.counter.display(f.caption.numbering) #it.body],font:latin-serif,size:9pt)
          }
          parts.last()
        })}else{table.cell(colspan:hdr.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(cap,table.hline(stroke:.6pt),..hdr.children,table.hline(stroke:.35pt)),..t.children.slice(1),table.hline(stroke:.6pt))
      }else{t}
    }
    f
  }
  slots.body
  if s("appendix")!=[]{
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
  if not blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    block(sticky:true,above:9pt,below:7.5pt,text(font:hei,weight:"bold",size:14pt,if english{[References]}else{[参考文献]}))
    {set text(size:9pt,top-edge:9pt);set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false);slots.at("bib_manual",default:none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:9pt,top-edge:9pt)
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  if english and (m("title_zh")!="" or s("abstract")!=[] or meta.keywords_list.len()>0){
    block(above:12pt,front-zh(tail:true))
  }
}
