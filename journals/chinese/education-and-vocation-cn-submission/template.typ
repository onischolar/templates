#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:3pt,below:3pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:21mm,top:23mm,bottom:22mm),columns:2,
    numbering:"1",number-align:center+bottom)
  set columns(gutter:14pt)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not meta.is_blind and ok(s("cover-letter")){
    page(columns:1,{
      row([投稿信],size:16pt,font:zh-strong,weight:"bold",pos:center,above:6pt,below:12pt,sticky:true)
      s("cover-letter")
    })
  }
  place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,{
  row(meta.title,size:19pt,font:zh-strong,pos:center,above:15pt,below:18pt,sticky:true)
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),size:12pt,font:zh-kai,pos:center,above:0pt,below:24pt)}
  let front(label,c)=if ok(c){row([#text(font:zh-strong,label)#c],font:zh-kai,size:10.5pt,above:1pt,below:1pt)}
  front([\[摘要\]],s("abstract"))
  if meta.keywords_list.len()>0{front([\[关键词\]],meta.keywords_list.join("；"))}
  if authors.len()>0{
    let data=authors.map(a=>{
      let names=a.affiliation_list.map(u=>u.name).filter(ok).dedup()
      [#a.name#if names.len()>0{[，#names.join("、")]}]
    }).join("；")
    front([\[作者简介\]],[#data#if ok(g("author_bio")){[。#g("author_bio")]}])
    front([\[基金项目\]],g("funding"))
  }
  if ok(g("clc")) or ok(g("doc_type")){
    front([],[
      #if ok(g("clc")){[#text(font:zh-strong)[\[中图分类号\]]#g("clc")]}
      #if ok(g("doc_type")){[　#text(font:zh-strong)[\[文献标识码\]]#g("doc_type")]}
    ])
  }
  }))
  let hnum(..ns)={
    let a=ns.pos();let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[（#n）]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-strong,size:11pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:38%,stroke:.5pt),clearance:10pt,gap:4pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){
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
  if not meta.is_blind and ok(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if ok(s("notes")){row([注释：],font:zh-strong,sticky:true);s("notes")}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献：],font:zh-strong,sticky:true,above:8pt)
    render-bib(s("bibliography"),size:10pt,leading:5pt)
  }
  let tail={
  row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",pos:center,above:14pt,sticky:true)
  if authors.len()>0{
    let en=authors.map(a=>a.at("name_en",default:"")).filter(ok)
    if en.len()>0{row(en.join(", "),font:latin-serif,pos:center,sticky:true)}
  }
  if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if ok(g("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
    place(bottom,scope:"parent",float:true,clearance:12pt,block(width:100%,tail))
  }
  if authors.len()>0{
    let mail=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
    if ok(g("contact")){row([联系方式：#g("contact")])}
    if ok(mail){row([电子邮箱：#mail])}
  }
}
