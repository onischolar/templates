#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let p=(left:24mm,right:24mm,top:24mm,bottom:24mm)
  set page(paper:"a4",margin:p,numbering:"1",number-align:bottom+right,columns:2)
  set columns(gutter:18pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:9pt,weight:"regular",pos:left,above:4pt,below:4pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
  let ens=authors.map(a=>a.at("affiliation_list",default:()).filter(u=>has(u.name))).flatten()
  let unit-number(a)=a.at("affiliation_list",default:()).map(u=>units.position(v=>v==u.name)).filter(x=>x!=none).map(x=>str(x+1)).dedup().join(",")
  let author-line(en:false)=authors.map(a=>{
    let name=if en{a.at("name_en",default:"")}else{a.name}
    if has(name){
      name
      let nums=unit-number(a)
      if has(nums){super(nums)}
      if has(m("corresponding")) and a.name==m("corresponding"){super(if en{[［Corresponding Author］]}else{[［通讯作者］]})}
    }
  }).filter(has).join(if en{h(1em)}else{h(1em)})
  let front={
    row(meta.title,size:18pt,weight:"bold",pos:center,below:12pt,sticky:true)
    if authors.len()>0{
      row(author-line(),size:12pt,weight:"bold",pos:center,below:8pt,sticky:true)
      if units.len()>0{
        for (i,u) in units.enumerate(){row([#(i+1)．#u],size:10pt,pos:center,above:1pt,below:2pt)}
      }
    }
    if has(s("abstract")){row([#strong[[摘　要]　]#s("abstract")],font:zh-fangsong,size:10pt)}
    if meta.keywords_list.len()>0{row([#strong[[关键词]　]#meta.keywords_list.join("；")],font:zh-fangsong,size:10pt)}
    if has(m("clc")) or has(m("document_code")){
      row([#if has(m("clc")){[[中图分类号] #m("clc")]} #h(1em)#if has(m("document_code")){[[文献标识码] #m("document_code")]}],size:9pt,weight:"bold")
    }
    if has(m("title_en")){row(m("title_en"),font:latin-serif,size:12pt,weight:"bold",pos:center,sticky:true)}
    if authors.len()>0 and has(m("title_en")){
      row(author-line(en:true),font:latin-serif,size:11pt,weight:"bold",pos:center,sticky:true)
      for (i,u) in units.enumerate(){
        let en=ens.find(v=>v.name==u).at("name_en",default:"")
        if has(en){row([#(i+1). #en],font:latin-serif,size:10pt,pos:center,above:1pt,below:2pt)}
      }
    }
    if has(s("abstract-en")){row([#strong[[Abstract]　]#s("abstract-en")],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0{row([#strong[[Keywords]　]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
  }
  let fund=if not meta.is_blind{
    if has(m("funding")){row([#strong[[基金项目]]　#m("funding")],size:9pt)}
    if has(m("funding_en")){row(m("funding_en"),font:latin-serif,size:9pt)}
  }else{none}
  let body-present=has(s("body")) or has(s("appendix")) or has(s("figures")) or has(s("tables")) or has(s("bibliography"))
  if body-present{
    context{
      if measure(front,width:175mm).height < 400pt{
        place(top,scope:"parent",float:true,clearance:12pt,front)
      }else{
        set page(columns:1)
        front
        pagebreak(weak:true)
      }
    }
  }else{
    set page(columns:1)
    front
  }
  if has(fund){
    context{
      if body-present and measure(fund,width:162mm).height < 100pt{
        place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{line(length:35mm,stroke:.5pt);fund}))
      }else{
        set page(columns:1)
        fund
      }
    }
  }
  set footnote(numbering:"(1)")
  show footnote.entry:set text(size:8.5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set block(inset:(left:2em))
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-serif,size:10pt,weight:"regular")
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){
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
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
  if has(s("bibliography")){
    heading(numbering:none)[参考文献]
    set text(size:9pt)
    s("bibliography")
  }
  let endmatter={
    if not meta.is_blind and (has(m("author_bio")) or has(m("contact")) or has(m("author_bio_en"))){
      line(length:30mm,stroke:.5pt)
      if has(m("author_bio")){row([#strong[[作者简介]]　#m("author_bio")],font:zh-serif,size:9pt)}
      if has(m("author_bio_en")){row(m("author_bio_en"),font:latin-serif,size:9pt)}
      if has(m("contact")){row([通讯信息：#m("contact")],font:zh-kai,size:9pt)}
      for a in authors{if has(a.at("email",default:"")){row([#a.name：#a.email],size:9pt)}}
    }
  }
  if has(endmatter){endmatter}
}
