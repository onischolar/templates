#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let input(k)=meta.at(k,default:"")
  let content(k)=slots.at(k,default:none)
  let names=if meta.is_blind{()}else{meta.authors}
  let organizations=names.map(a=>a.at("affiliation_list",default:())).flatten()
  let institutes=organizations.map(a=>a.name).filter(has).dedup()
  let paper-geo=(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+center)
  let textwidth=170mm
  set document(title:meta.title,author:names.map(a=>a.name))
  set page(..paper-geo,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  show footnote.entry:set text(size:8.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let line-entry(c,sz:10.5pt,font:zh-serif,weight:"regular",pos:left,gap:4pt,keep:false)=block(width:100%,sticky:keep,below:gap,{
    set text(font:font,size:sz,weight:weight)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let byline(en:false)=names.map(a=>{
    let ta=a.at("name_en",default:"")
    if en and has(ta){ta}else{a.name}
    let same=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in institutes).dedup()
    if institutes.len() > 1 and same.len() > 0{super(same.map(u=>str(institutes.position(x=>x==u)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"　"})
  let affiliation(en:false)={
    let rows=()
    for (i,u) in institutes.enumerate(){
      let a=organizations.find(x=>x.name==u and has(x.at("name_en",default:"")))
      let v=if en{if a!=none{a.name_en}}else{u}
      if has(v){rows.push(if institutes.len() > 1{[#(i+1). #v]}else{v})}
    }
    rows.join(if en{"; "}else{"；"})
  }
  let title-section()={
    line-entry(meta.title,sz:20pt,font:zh-strong,pos:center,gap:10pt,keep:true)
    if names.len() > 0{
      line-entry(byline(),sz:12pt,font:zh-kai,pos:center,keep:true)
      if has(affiliation()){line-entry([（#affiliation()）],sz:9.5pt,pos:center,gap:7pt,keep:has(content("abstract")))}
    }
    if has(content("abstract")){line-entry([#strong[摘　要：]#content("abstract")],sz:9.5pt,keep:meta.keywords_list.len() > 0)}
    if meta.keywords_list.len() > 0{line-entry([#strong[关键词：]#meta.keywords_list.join("；")],sz:9.5pt)}
    let tags=()
    for (k,l) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")){if has(input(k)){tags.push([#strong[#l]#input(k)])}}
    if tags.len() > 0{line-entry(tags.join(h(1.5em)),sz:9pt,gap:8pt)}
    if has(input("title_en")) or has(content("abstract-en")) or meta.keywords_en_list.len() > 0{
      if has(input("title_en")){line-entry(input("title_en"),font:latin-serif,weight:"bold",sz:16pt,pos:center,gap:7pt,keep:true)}
      if names.len() > 0{
        line-entry(byline(en:true),font:latin-serif,sz:11pt,pos:center,keep:true)
        if has(affiliation(en:true)){line-entry([( #affiliation(en:true) )],font:latin-serif,sz:9.5pt,pos:center,keep:has(content("abstract-en")))}
      }
      if has(content("abstract-en")){line-entry([#strong[Abstract: ]#content("abstract-en")],font:latin-serif,sz:10pt,keep:meta.keywords_en_list.len() > 0)}
      if meta.keywords_en_list.len() > 0{line-entry([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,sz:10pt,gap:8pt)}
    }
  }
  let author-info=if meta.is_blind{()}else{
    (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")).filter(x=>has(input(x.first())))
  }
  let info()=block(width:100%,{
    line(length:35%,stroke:.5pt)
    set text(font:zh-serif,size:8.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    for (k,l) in author-info{[#strong[#l]#input(k)];parbreak()}
  })
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len() <= 3{numbering("1.1",..n)}else{[（#n.last()）]}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:2):set text(size:11pt)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:6pt,below:5pt,sticky:true)
  show heading:set align(left)
  show heading.where(body:[引言]):set heading(numbering:none)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  let body-section()={
    if has(content("body")){content("body")}
    if has(content("appendix")){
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
    if not meta.is_blind and has(content("acknowledgements")){heading(numbering:none)[致谢];content("acknowledgements")}
    if has(content("bibliography")){
      line-entry([参考文献：],font:zh-strong,keep:true)
      {set par(justify:false);render-bib(content("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)}
    }
  }
  context{
    let hgt=measure(block(width:textwidth,title-section()),width:textwidth).height
    let note-hgt=if author-info.len() > 0{measure(info(),width:textwidth).height}else{0pt}
    if has(content("body")) and hgt+note-hgt+65pt < 255mm{
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,title-section()))
      if author-info.len() > 0{place(bottom,scope:"parent",float:true,clearance:7pt,info())}
      body-section()
    }else{
      set page(..paper-geo,columns:1)
      if author-info.len() > 0 and note-hgt < 55mm{place(bottom,float:true,clearance:7pt,info())}
      title-section()
      if author-info.len() > 0 and note-hgt >= 55mm{info()}
      if has(content("body")){set page(..paper-geo,columns:2);body-section()}else{body-section()}
    }
  }
}
