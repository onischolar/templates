#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i,last)=>if i>0 {block({[མུ་མཐུད།];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  // Tibetan stacks extend both above and below the Latin line box. Use actual
  // glyph bounds, not a fixed baseline edge, for body text and following blocks.
  set text(font:zh-serif,size:14pt,lang:"bo",top-edge:"bounds",bottom-edge:"bounds")
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let line(c,size:14pt,weight:"regular",pos:left,language:"bo",above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:if language=="en"{latin-serif}else{zh-serif},lang:language,size:size,weight:weight,
        top-edge:if language=="bo"{"bounds"}else{"cap-height"},
        bottom-edge:if language=="bo"{"bounds"}else{"baseline"})
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:pos==left)
      align(pos,c)
    })
  }
  line(meta.title,size:19pt,weight:"bold",pos:center,above:8pt,below:12pt,sticky:true)
  if authors.len()>0 {
    line(authors.map(a=>a.name).join("　"),pos:center,sticky:true)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0{line(units.join("；"),size:12pt,pos:center,sticky:true)}
    if has(m("contact")){line(m("contact"),size:12pt)}
    if has(m("author_bio")){line([རྩོམ་པ་པོ། #m("author_bio")],size:12pt)}
    if has(m("funding")){line([རྣམ་གྲངས། #m("funding")],size:12pt)}
  }
  if has(s("abstract")){line([#strong[ནང་དོན་གནད་བསྡུས།] #s("abstract")])}
  if meta.keywords_list.len()>0{line([#strong[གནད་ཚིག །] #meta.keywords_list.join("；")],below:10pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,weight:"bold",size:14pt)
  show heading.where(level:1):set text(size:16pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:10pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[རི་མོ།])
  show figure.where(kind:table):set figure(supplement:[རེའུ་མིག])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    align(center,c)
    if c.position==top{v(8pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:11pt)
  set math.equation(numbering:"(1)",supplement:[མཉམ་བྱ།])
  s("body")
  if has(s("appendix")){heading(numbering:none)[ཟུར་བཀོད།];s("appendix")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind and has(s("acknowledgements")){line(s("acknowledgements"))}
  if has(s("bibliography")){
    heading(numbering:none)[དཔྱད་གཞིའི་ཡིག་རིགས།]
    s("bibliography")
  }
  if has(m("title_zh")) or has(s("abstract-zh")) or has(m("keywords_zh")){
    line(m("title_zh"),size:16pt,weight:"bold",language:"zh",pos:center,sticky:true)
    if authors.len()>0{
      if has(m("author_names_zh")){line(m("author_names_zh"),language:"zh",size:12pt,pos:center)}
      if has(m("author_bio_zh")){line([作者简介：#m("author_bio_zh")],language:"zh",size:11pt)}
      if has(m("funding_zh")){line([基金项目：#m("funding_zh")],language:"zh",size:11pt)}
    }
    if has(s("abstract-zh")){line([#strong[摘要：]#s("abstract-zh")],language:"zh",size:11pt)}
    if has(m("keywords_zh")){line([#strong[关键词：]#m("keywords_zh")],language:"zh",size:11pt)}
  }
  if has(m("title_en")) or has(s("abstract-en")){
    line(m("title_en"),size:16pt,language:"en",pos:center,sticky:true)
    if authors.len()>0 {
      let english=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if english.len()>0{line(english.join(", "),language:"en",size:12pt,pos:center)}
    }
    if has(s("abstract-en")){line([#strong[Abstract:] #s("abstract-en")],language:"en",size:12pt)}
    if meta.keywords_en_list.len()>0{line([#strong[Keywords:] #meta.keywords_en_list.join("; ")],language:"en",size:12pt)}
  }
}
