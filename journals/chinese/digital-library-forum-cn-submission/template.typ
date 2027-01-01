#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  let byline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}]}
  }).filter(has).join(if en{"  "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[#(i+1). ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.65pt,spacing:6.65pt,justify:true)
  let row(c,font:zh-serif,size:12pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:2em,leading:1.35pt,spacing:1.35pt,justify:true)
  let author-notes()={
    let fund=m(if meta.is_blind{"funding_blind"}else{"funding"})
    let date=m("received")
    if has(fund) or has(date){
      footnote(numbering:_=>"*",{
        if has(date){[收稿日期：#date]}
        if has(date) and has(fund){parbreak()}
        if has(fund){[基金项目：#fund]}
      })
    }
  }
  let titles(en:false)={
    if en{
      if has(m("title_en")){block(width:100%,above:8pt,below:4pt,align(center,text(font:latin-serif,size:14pt,weight:"bold",m("title_en"))))}
      if people.len()>0{
        block(width:100%,align(center,text(font:latin-serif,size:10.5pt,byline(en:true))))
        if has(unitline(en:true)){block(width:100%,align(center,text(font:latin-serif,size:10.5pt,[(#unitline(en:true))])))}
      }
    }else{
      
      block(width:100%,sticky:true,align(center,[
        #text(font:zh-serif,size:15pt,weight:"bold",meta.title)#author-notes()
        #if has(m("subtitle")){linebreak();text(font:zh-serif,size:10.5pt,weight:"bold",[——#m("subtitle")])}
      ]))
      if people.len()>0{
        block(width:100%,above:5pt,below:4pt,align(center,text(font:zh-serif,size:10.5pt,weight:"bold",byline())))
        if has(unitline()){block(width:100%,align(center,text(font:zh-serif,size:10.5pt,weight:"bold",[(#unitline())])))}
      }
    }
  }
  let abs(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if has(content){row([#strong(if en{[Abstract: ]}else{[摘要：]})#content],font:if en{latin-serif}else{zh-serif},size:10.5pt,base:20pt,space:0pt)}
    if kw.len()>0{row([#strong(if en{[Keywords: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:10.5pt,base:20pt,space:0pt)}
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if ns.len()<=3{numbering("1.1",..ns)}
    else if ns.len()==4{
      if ns.last()<=20{str.from-unicode(0x2473+ns.last())}else{numbering("（1）",ns.last())}
    }else{numbering("①",ns.last())}
  })
  show heading:set text(font:zh-serif,size:10.5pt)
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong)
  show heading.where(level:3):set text(font:zh-kai)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:10pt,below:6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2).or(heading.where(level:3)):set par(first-line-indent:(amount:2em,all:true),justify:false)
  show heading.where(level:4).or(heading.where(level:5)):it=>[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.3em)}#it.body#h(.5em)
  ]
  let figure-layout(parts)={
    let captions={parts.words;parts.captions}
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(above:.35em,align(left,text(font:zh-strong,size:9pt,parts.note)))}
    parts.footnotes
  }
  show:oni-figures.with(layout:figure-layout,translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:.5pt,align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.5pt,spacing:0pt)
  set math.equation(numbering:"（1）",supplement:[式])
  let appendices(doc)={
    counter(heading).update(0)
    set heading(supplement:[附录],numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1{[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    let nodes=doc.fields().at("children",default:(doc,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:1)==1)
    let part(c,letter)={
      for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
      counter(math.equation).update(0)
      let n(i)=letter+str(i)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n)
      set math.equation(numbering:i=>"("+n(i)+")")
      c
    }
    if cuts.len()==0{heading(numbering:none)[附录 A];counter(heading).update(1);part(doc,"A")}
    else{for (i,start) in cuts.enumerate(){
      let stop=cuts.at(i+1,default:nodes.len())
      nodes.at(start)
      let pre=if i==0{nodes.slice(0,start)}else{()}
      part((pre+nodes.slice(start+1,stop)).join(),numbering("A",i+1))
    }}
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,hanging-indent:2em)
  }
  titles()
  abs()
  if has(m("classification")) or has(m("article_doi")){row([#if has(m("classification")){[中图分类号：#m("classification") #h(1em)]}#if has(m("article_doi")){[DOI：#m("article_doi")]}],size:10.5pt,base:20pt)}
  if not meta.is_blind and has(m("citation_format")){row([引文格式：#m("citation_format")],size:10.5pt,base:20pt)}
  if has(s("introduction")){oni-run-in-headings(s("introduction"))}
  if has(s("body")){oni-run-in-headings(s("body"))}
  if has(s("appendix")){appendices(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],size:11pt)}
  statement([作者贡献：],"author-contributions",size:12pt)
  statement([利益冲突：],"competing-interests",size:12pt)
  statement([伦理声明：],"ethics-statement",size:12pt)
  statement([AI使用声明：],"ai-disclosure",size:12pt)
  refs()
  if not meta.is_blind{
    if has(m("author_details")){row([#text(font:zh-strong)[作者简介]],size:10.5pt,base:20pt);row(m("author_details"),size:10.5pt,base:20pt)}
    for (i,a) in people.enumerate(){
      if i>0 and a.at("corresponding",default:false) and has(a.at("email",default:"")){
        row([#a.name，通信作者，E-mail：#a.email],size:10.5pt,base:20pt)
      }
    }
    if has(m("contact")){row([联系方式：#m("contact")],size:10.5pt,base:20pt)}
  }
  titles(en:true)
  abs(en:true)
}
