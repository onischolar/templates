#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.caption
      v(4pt)
      p.body
      if p.note!=none{align(left,text(size:8pt,p.note))}
    }else{
      p.body
      if p.note!=none{align(center,text(size:8pt,p.note))}
      p.caption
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
    if filled(n){[#n#if units.len()>1 and indices.len()>0{super(indices.join(",") + ")")}#if a.at("corresponding",default:false){super("†")}]}
  }).filter(filled).join(h(1em))
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+") "}#if en{unit-en(u).name_en}else{u}]).join(linebreak())
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:18mm,top:28mm,bottom:18mm),columns:2,numbering:"1",number-align:center+bottom)
  set columns(gutter:22pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line-block(c,size:10pt,font:zh-serif,bold:false,a:left,space:6pt,sticky:false,indent:0pt,lang:"zh")=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},lang:lang)
      set par(first-line-indent:(amount:indent,all:true),leading:5pt,spacing:5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line-block(meta.title,font:zh-strong,size:21pt,a:center,bold:true,space:16pt,sticky:true)
    line-block(author-names(),font:zh-fangsong,size:12pt,a:center,space:8pt,sticky:true)
    if units.len()>0{line-block([（#addresses()）],size:8pt,a:center,sticky:true)}
    if filled(slot("abstract")){line-block([#text(font:zh-strong,weight:"bold")[摘要　]#slot("abstract")],size:9pt,indent:2em)}
    if meta.keywords_list.len()>0{line-block([#text(font:zh-strong,weight:"bold")[关键词　]#meta.keywords_list.join("；")],size:9pt,indent:2em)}
    if filled(field("clc")) or filled(field("doi")){line-block([#if filled(field("clc")){[#text(font:zh-strong)[中图分类号　]#field("clc")]}#if filled(field("doi")){[　 DOI：#field("doi")]}],size:9pt,indent:2em)}
  }
  let tail={
    line-block(field("title_en"),font:latin-serif,size:18pt,bold:true,a:center,space:12pt,sticky:true,lang:"en")
    line-block(author-names(en:true),font:latin-serif,size:12pt,a:center,sticky:true,lang:"en")
    if units.any(u=>unit-en(u)!=none){line-block([(#addresses(en:true))],font:latin-serif,size:8pt,a:center,lang:"en")}
    if filled(slot("abstract-en")){line-block([#strong[Abstract　]#slot("abstract-en")],font:latin-serif,size:10.5pt,indent:2em,lang:"en")}
    if meta.keywords_en_list.len()>0{line-block([#strong[Keywords　]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,indent:2em,lang:"en")}
  }
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let notes=()
  if not meta.is_blind{
    if filled(field("funding")){notes.push([#sym.ast 基金项目：#field("funding")])}
    if filled(field("author_bio")){notes.push([第一作者：#field("author_bio")])}
    if filled(field("correspondence")){notes.push([† 通信作者：#field("correspondence")])}
    if filled(field("received")){notes.push([收稿日期：#field("received")])}
  }
  let first-notes()={
    if notes.len()>0{
      footnote(numbering:_=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  let has-main=filled(slot("body")) or filled(slot("bibliography")) or filled(slot("bib_manual")) or filled(slot("appendix"))
  if has-main{
    context {
      if oni-exceeds-page(front,columns:1){
        page(columns:1)[#first-notes()#front]
      }else{
        place(top,scope:"parent",float:true,front)
        first-notes()
      }
    }
  }else{
    set page(columns:1)
    first-notes()
    front
  }
  set heading(numbering:(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join("."),supplement:[节])
  show heading:set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(slot("acknowledgements")){line-block([#strong[致谢　]#slot("acknowledgements")])}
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
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    if filled(slot("body")){heading[参考文献]}else{heading(numbering:none)[参考文献]}
    {
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      render-bib(slots.bibliography)
    }
  }
  if filled(tail){
    if has-main{
      context{
        let need=measure(tail,width:174mm).height
        let available=297mm - 18mm - here().position().y
        if need + 12pt <= available{
          place(bottom,scope:"parent",float:true,tail)
        }else{
          page(columns:1,tail)
        }
      }
    }else{
      set page(columns:1)
      tail
    }
  }
}
