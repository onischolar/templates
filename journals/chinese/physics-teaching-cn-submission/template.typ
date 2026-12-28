#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let row(c,size:10.5pt,font:zh-serif,pos:left,bold:false,above:0pt,below:10.5pt*.25)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,leading:10.5pt*.25,spacing:10.5pt*.25,justify:pos==left)
    align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:3cm,right:2.5cm,top:2.8cm,bottom:2.5cm),
    numbering:"1",number-align:center+bottom,footer-descent:12pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10.5pt*.25,spacing:10.5pt*.25,justify:true)
  row(meta.title,size:16pt,font:zh-serif,pos:center,bold:true,below:7pt)
  for a in authors {
    let affiliations=a.affiliation_list.filter(u=>has(u.name)).map(u=>u.name).dedup()
    row([#a.name#if affiliations.len()>0 { [（#affiliations.join("；")）] }],size:12pt,pos:center,below:10.5pt*.25)
  }
  if has(s("abstract")) {row([#strong[摘要] #s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词] #meta.keywords_list.join("；")])}
  if named and has(g("funding")) {row([#strong[基金项目：]#g("funding")])}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(g("title_en")) {row(g("title_en"),size:14pt,font:latin-serif,pos:center,bold:true,above:5pt)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],size:12pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],size:12pt,font:latin-serif)}
  }
  if has(s("abstract")) or meta.keywords_list.len()>0 {v(10.5pt*2.5)}
  set heading(numbering:"1.1")
  show heading:it=>block(width:100%,sticky:true,above:if it.level==1 {9pt}else{4pt},below:if it.level==1 {9pt}else{3pt},{
    set par(first-line-indent:0pt,leading:10.5pt*.25,spacing:10.5pt*.25,justify:false)
    let mark=if it.numbering!=none {context [#counter(heading).display(it.numbering)#h(.6em)]}else{[]}
    if it.level==1 {align(center,text([#mark#it.body],font:zh-strong,size:10.5pt,weight:"bold"))}
    else {text([#h(2em)#mark#it.body],font:if it.level==2 {zh-kai}else{zh-serif},size:10.5pt)}
  })
  show figure:set block(above:10.5pt*.5,below:10.5pt*.5)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:7.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:.5pt)
  show table:set text(size:7.5pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"①",supplement:[式])
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set footnote.entry(indent:0pt,gap:3pt,clearance:10.5pt*1.25)
  slots.body
  if has(s("appendix")) {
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
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    row([参考文献],size:9pt,font:zh-strong,bold:true,above:8pt)
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if overrides.len()>0 and slots.bib_entries.len()>0 {
      let entries=slots.bib_entries.map(e=>{
        let o=overrides.find(x=>x.first()==e.key)
        if o!=none {e.insert("body",if e.label==none {[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        e
      })
      set text(size:9pt)
      render-bib(s("bib_manual"),size:9pt,leading:10.5pt*.25)
      oni-bib-default(entries:entries,leading:10.5pt*.25)
    }else{render-bib(s("bibliography"),size:9pt,leading:10.5pt*.25)}
  }
  if has(g("word_count")) and g("word_count")!=0 {row([全文字数：#g("word_count")],size:9pt,above:6pt)}
  if named {
    if has(g("author_bio")) {row([作者简介：#g("author_bio")],size:9pt,above:6pt)}
    if has(g("author_contact")) {row([#strong[作者的联系方式：]#g("author_contact")],size:9pt,above:6pt)}
    else {
      let contacts=authors.filter(a=>has(a.at("name_en",default:"")) or has(a.at("email",default:"")))
      if contacts.len()>0 {
        row([作者的联系方式：],size:9pt,bold:true,above:6pt)
        for a in contacts {
          row([#a.name#if has(a.at("name_en",default:"")) { [（#a.name_en）] }
            #if has(a.at("email",default:"")) { [　邮箱：#a.email] }],size:9pt)
        }
      }
    }
  }
}
