#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    if p.above{
      p.captions
      v(4pt)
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
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if units.len()>1 and indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:21cm,height:28.5cm,margin:(x:25mm,y:30mm),columns:2,numbering:"1",number-align:center+bottom)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:3.5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line(meta.title,size:22pt,font:zh-strong,bold:true,a:center,space:12pt,sticky:true)
    if filled(field("subtitle")){line([——#field("subtitle")],font:zh-strong,size:16pt,a:center,sticky:true)}
    line(author-names(),size:12pt,font:zh-kai,a:center,sticky:true)
    if units.len()>0 {line([（#addresses()）],font:zh-serif,size:10.5pt,a:center,sticky:true)}
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],font:zh-serif,size:10.5pt)}
    if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-serif,size:10.5pt)}
    let codes=()
    if filled(field("clc")){codes.push([中图分类号：#field("clc")])}
    if filled(field("document_code")){codes.push([文献标志码：#field("document_code")])}
    if filled(field("article_number")){codes.push([文章编号：#field("article_number")])}
    if codes.len()>0{line(codes.join(h(2em)),size:9pt)}
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:15pt,bold:true,a:center,space:10pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:12pt,a:center,sticky:true)
    if units.any(u=>unit-en(u)!=none){line(emph(addresses(en:true)),font:latin-serif,size:10.5pt,a:center,sticky:true)}
    if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join(", ")],font:latin-serif,size:10.5pt)}

  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind {
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
  }
  let first-notes()={
    if notes.len()>0{
      footnote(numbering:_=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  if filled(slot("body")){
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
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
  show heading:set block(sticky:true,above:4.5pt,below:4.5pt)
  show heading.where(level:1):set block(above:5pt,below:5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.where(kind:image):set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set text(size:9pt)
  show figure.where(kind:table):set text(size:9pt)
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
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
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献],font:zh-strong,bold:true,a:center,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  }
  if not meta.is_blind {
    if filled(field("received")) or filled(field("revised")){line([#if filled(field("received")){[收稿日期：#field("received")]}　#if filled(field("revised")){[修订日期：#field("revised")]}],size:9pt)}
    if filled(field("author_bio")){line([作者简介：],font:zh-strong,size:9pt,bold:true,sticky:true);line(field("author_bio"),size:9pt)}
    if filled(field("correspondence")){line([通信作者：#field("correspondence")],size:9pt)}
  }

}
