#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.captions
      v(3pt)
      p.body
    }else{
      p.body
      p.captions
    }
    if p.note!=none{p.note}
    p.footnotes
  })
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let person(a,en:false)={
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let mail=a.at("email",default:none)
    let addr=a.affiliation_list.map(u=>u.at(if en{"name_en"}else{"name"},default:"")).filter(filled).dedup().join(if en{", "}else{"，"})
    if filled(n){[#strong(n)#if filled(mail){[ <#mail>]}#if filled(addr){if en{[, ]}else{[，]}; addr}]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:4.5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  // Explanatory endnotes are distinct from MLA parenthetical citations.
  let note-label(n)=label("cfl-endnote-"+str(n))
  let mark(n)=[(#n)]
  set footnote(numbering:mark)
  set footnote.entry(separator:[],gap:0pt,clearance:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),mark(n)))
  }
  let entry-label(c)=text(font:zh-strong,weight:"bold",c)
  let front={
    line(meta.title,size:18pt,font:zh-serif,bold:true,a:center,space:12pt,sticky:true)
    if filled(slot("abstract")){line([#h(2em)#entry-label[内容提要：]#slot("abstract")],font:zh-fangsong,size:10.5pt)}
    if meta.keywords_list.len()>0{line([#h(2em)#entry-label[关键词：]#meta.keywords_list.join("　")],font:zh-fangsong,size:10.5pt)}
    if authors.len()>0 or (not meta.is_blind and filled(field("author_bio"))){
      line([#h(2em)#entry-label[作者：]#authors.map(a=>person(a)).filter(filled).join("；")#if filled(field("author_bio")){[。#field("author_bio")]}#if filled(field("funding")){[。基金项目：#field("funding")]}#if filled(field("correspondence")){[。#field("correspondence")]}],font:zh-fangsong,size:10.5pt)
    }else if not meta.is_blind{
      if filled(field("funding")){line([#h(2em)#strong[基金项目：]#field("funding")],font:zh-fangsong,size:10.5pt)}
      if filled(field("correspondence")){line([#h(2em)#strong[联系方式：]#field("correspondence")],font:zh-fangsong,size:10.5pt)}
    }
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,space:10pt,sticky:true)}
    if filled(slot("abstract-en")){line([#h(2em)#strong[ABSTRACT: ]#slot("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0{line([#h(2em)#strong[Keywords: ]#meta.keywords_en_list.join(" ")],font:latin-serif,size:10.5pt)}
    let en-authors=authors.map(a=>person(a,en:true)).filter(filled)
    if en-authors.len()>0 or (not meta.is_blind and filled(field("author_bio_en"))){
      line([#h(2em)#strong[Author: ]#en-authors.join("; ")#if filled(field("author_bio_en")){[. #field("author_bio_en")]}],font:latin-serif,size:10.5pt)
    }
  }
  front
  set heading(numbering:none,supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show heading:set align(center)
  show heading.where(level:1):set block(above:5pt,below:5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  if filled(slot("appendix")){heading(numbering:none)[附录];slot("appendix")}
  context{
    let notes=query(footnote)
    if notes.len()>0{
      line([注释],font:zh-strong,bold:true,sticky:true)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#mark(n)#note-label(n) #f.body]
        })
      }
    }
  }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([引用作品（Works Cited）],font:zh-strong,bold:true,a:left,sticky:true)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4pt)
  }

}
