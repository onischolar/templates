#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  show:oni-caption-en-above
  let present(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let content(k)=slots.at(k,default:none)
  let au=if meta.is_blind{()}else{meta.authors}
  let organizations=au.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=organizations.map(x=>x.name).filter(present).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:24mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let band(c,font:zh-serif,size:10.5pt,w:"regular",pos:left,after:5pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  let names(en:false)=au.map(a=>{
    let translated=a.at("name_en",default:"")
    if en and present(translated){translated}else{a.name}
    let nums=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(v=>v==x)+1))
    if units.len()>1 and nums.len()>0{super(nums.join(","))}
    if a.at("corresponding",default:false){super(text("*"))}
  }).join(if en{", "}else{"，"})
  let affiliations(en:false)={
    let rows=()
    for (i,u) in units.enumerate(){
      let e=organizations.find(x=>x.name==u and present(x.at("name_en",default:"")))
      let value=if en{if e!=none{e.name_en}}else{u}
      if present(value){rows.push(if units.len()>1{[#(i+1). #value]}else{value})}
    }
    rows.join(if en{"; "}else{"；"})
  }
  band(meta.title,font:zh-strong,size:19pt,w:"bold",pos:center,after:9pt,keep:true)
  if au.len()>0{
    band(names(),font:zh-kai,size:13pt,pos:center,keep:true)
    if present(affiliations()){band([（#affiliations()）],pos:center,after:9pt)}
  }
  if present(content("abstract")){band([#strong[摘　要：]#content("abstract")],font:zh-kai,keep:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{band([#strong[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  for (k,l) in (("clc","中图分类号："),("document_code","文献标识码：")){
    if present(field(k)){codes.push([#strong(l)#field(k)])}
  }
  if codes.len()>0{band(codes.join(h(2em)),size:9.5pt)}
  if present(field("title_en")) or present(content("abstract-en")) or meta.keywords_en_list.len()>0{
    if present(field("title_en")){band(field("title_en"),font:latin-serif,size:14pt,w:"bold",pos:center,after:7pt,keep:true)}
    if au.len()>0{
      band(names(en:true),font:latin-serif,size:11pt,pos:center,keep:true)
      if present(affiliations(en:true)){band([( #affiliations(en:true) )],font:latin-serif,pos:center)}
    }
    if present(content("abstract-en")){band([#strong[Abstract: ]#content("abstract-en")],font:latin-serif,keep:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{band([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,after:10pt)}
  }
  if not meta.is_blind{
    let foot=(("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(x=>present(field(x.first())))
    if foot.len()>0{
      let info=block(width:100%,{
        line(length:30%,stroke:.5pt)
        for(k,l) in foot{band([#strong(l)#field(k)],size:9pt,after:3pt)}
      })
      context{if measure(info,width:162mm).height < 50mm{place(bottom,float:true,clearance:8pt,info)}else{info}}
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:13pt,weight:"bold")
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if present(content("body")){content("body")}
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if present(content("appendix")){ render-appendix(content("appendix")) }
  if not meta.is_blind and present(content("acknowledgements")){heading(numbering:none)[致谢];content("acknowledgements")}
  if present(content("bibliography")){
    band([参考文献：],font:zh-strong,size:12pt,keep:true)
    {set par(justify:false);render-bib(content("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
  }
}
