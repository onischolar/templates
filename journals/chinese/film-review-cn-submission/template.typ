#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let get(k)=meta.at(k,default:"")
  let content(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ],())
  let writers=if meta.is_blind{()}else{meta.authors.slice(0,calc.min(2,meta.authors.len()))}
  let all=writers.map(a=>a.affiliation_list).flatten()
  let units=all.map(a=>a.name).filter(present).dedup()
  let authors=writers.map(a=>a.name).join("　")
  let units-line=units.join("；")
  set document(title:meta.title,author:if meta.is_blind{()}else{meta.authors.map(a=>a.name)})
  set page(paper:"a4",margin:25.4mm,columns:2,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:zh-serif,weight:"regular",a:left,sticky:false,space:6pt)=if present(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:.5em,spacing:.5em,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let notes=()
  if not meta.is_blind{
    if present(get("funding")){notes.push([基金项目：#get("funding")])}
    if present(get("author_bio")){notes.push([作者简介：#get("author_bio")])}
  }
  set footnote(numbering:"①")
  let front={
    line(meta.title,font:zh-serif,weight:"bold",size:20pt,a:left,sticky:true,space:9pt)
    line(get("title_en"),font:latin-serif,weight:"bold",size:13pt,a:left,sticky:true,space:6pt)
    line(authors,a:left,sticky:true)
    if not meta.is_blind and meta.authors.len()>2{line([本刊每篇最多两位作者。另列作者（供核对，非投稿署名）：#meta.authors.slice(2).map(a=>a.name).join("、")],size:10.5pt,a:left)}
    if units.len()>0{line(units-line,size:10.5pt,a:left,sticky:true)}
    if present(content("abstract")){line([#strong[〖摘　要〗] #content("abstract")],size:10.5pt)}
    if meta.keywords_list.len()>0{line([#strong[〖关键词〗] #meta.keywords_list.join("；")],size:10.5pt)}
  }
  if present(content("body")){place(top,scope:"parent",float:true,front)}else{set page(columns:1);front}
  if not meta.is_blind{
    if present(get("mail_address")){notes.push([邮寄地址：#get("mail_address")])}
    if present(get("phone")){notes.push([联系电话：#get("phone")])}
    if present(get("contact_email")){notes.push([电子邮箱：#get("contact_email")])}
  }
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
  let head-number(..ns)={
    let n=ns.pos()
    let i=n.last()
    if n.len()==1{numbering("一、",i)}
    else if n.len()==2{numbering("（一）",i)}
    else if n.len()==3{numbering("1.",i)}
    else{numbering("（1）",i)}
  }
  set heading(numbering:head-number,supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:4pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  content("body")
  if not meta.is_blind and present(content("acknowledgements")){line([#strong[致谢：]#content("acknowledgements")],size:10.5pt)}
  if present(content("appendix")){
    let appendix-content = content("appendix")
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
  set page(columns:1) if present(content("bibliography")) or present(content("bib_manual"))
  if present(content("bibliography")) or present(content("bib_manual")){
    line([参考文献：],font:zh-strong,weight:"bold",sticky:true)
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
      let manual=content("bib_manual")
      if manual!=none{manual}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:5.25pt)
    }
  }
}
