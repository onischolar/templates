#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let filled(x)=x not in (none,"",[],[ ])
  let v(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let aa=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:27mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:28%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let front(c,font:zh-serif,size:11pt,weight:"regular",pos:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  front(meta.title,font:zh-strong,size:22pt,weight:"bold",pos:center,after:12pt,keep:aa.len()>0 or filled(v("subtitle")))
  if filled(v("subtitle")){front([——#v("subtitle")],size:15pt,pos:center,keep:aa.len()>0 or filled(s("abstract-en")) or meta.keywords_en_list.len()>0)}
  if aa.len()>0{front(aa.map(a=>a.name).join("　"),font:zh-kai,size:14pt,pos:center,after:11pt)}
  if filled(s("abstract")){front([#strong[〖内容提要〗]#s("abstract")])}
  if meta.keywords_list.len()>0{front([#strong[〖关键词〗]#meta.keywords_list.join("　")],after:12pt)}
  set heading(numbering:none)
  show heading:set text(font:zh-strong,size:13pt)
  show heading.where(level:1):set text(size:15pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:10pt,below:7pt,sticky:true)
  show heading.where(level:1):set align(center)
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
  if filled(s("body")){s("body")}
  if filled(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if not meta.is_blind and filled(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if filled(s("bib_manual")){front([补充参考文献],font:zh-strong,keep:true);s("bib_manual")}
  if not meta.is_blind{
    for a in aa{
      let u=a.at("affiliation_list",default:()).map(x=>x.name).filter(filled)
      if u.len()>0{front([〖作者〗#a.name，#u.join("；")],size:10.5pt)}
    }
    for(k,label) in (("author_bio","作者简介"),("funding","基金项目"),("contact_address","联系方式"),("corresponding_info","通信作者")){
      if filled(v(k)){front([〖#label〗#v(k)],size:10.5pt)}
    }
  }
  if filled(v("title_en")) or filled(s("abstract-en")) or meta.keywords_en_list.len()>0 or aa.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
    if filled(v("title_en")){front(v("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,keep:aa.len()>0 or filled(s("abstract-en")) or meta.keywords_en_list.len()>0)}
    if aa.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){front(aa.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),font:latin-serif,pos:center,keep:filled(s("abstract-en")) or meta.keywords_en_list.len()>0)}
    if filled(s("abstract-en")){front([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
