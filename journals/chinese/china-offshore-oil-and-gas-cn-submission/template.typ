#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    if p.kind==image {
      p.body
      if p.note!=none {block(width:100%,above:4pt,align(center,text(size:9pt,p.note)))}
      p.captions
    } else {
      p.words
      p.captions
      v(5pt)
      p.body
      if p.note!=none {block(width:100%,above:4pt,align(center,text(size:7.5pt,p.note)))}
    }
    p.footnotes
  })
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:5.25pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line(meta.title,size:22pt,font:zh-strong,bold:true,a:center,space:12pt,sticky:true)
    line(author-names(),font:zh-kai,size:14pt,a:center,sticky:true)
    if units.len()>0 {
      for (i,u) in units.enumerate(){line([#str(i+1) #u],size:10.5pt,a:center,space:2pt,sticky:true)}
    }
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],font:zh-fangsong,size:10.5pt)}
    if meta.keywords_list.len()>0 {line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-fangsong,size:10.5pt)}
    if filled(field("clc")) or filled(field("document_code")){line([#if filled(field("clc")){[中图分类号：#field("clc")]} #if filled(field("document_code")){[文献标识码：#field("document_code")]}],font:zh-fangsong,size:10.5pt)}
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,space:7pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
    for (i,u) in units.enumerate().filter(((i,u))=>unit-en(u)!=none){line([#str(i+1) #unit-en(u).name_en],font:latin-serif,size:10.5pt,a:center,space:2pt,sticky:true)}
    if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  }
  front
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind {
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
    if filled(field("author_bio")){notes.push([第一作者简介：#field("author_bio")])}
    if filled(field("correspondence")){notes.push([通信作者：#field("correspondence")])}
  }
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
  set heading(numbering:(..nums)=>if nums.pos().len()==4{"("+str(nums.pos().last())+")"}else{nums.pos().map(str).join(".")},supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(font:zh-strong,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
  show heading:set block(sticky:true,above:4.5pt,below:4.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  if filled(slot("appendix")){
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
  if filled(slot("symbols")){line([符 号 注 释],font:zh-strong,size:9pt,bold:true,a:center,sticky:true); text(size:7.5pt,slot("symbols"))}
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献],font:zh-strong,size:9pt,bold:true,a:left,sticky:true)
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  }
}
