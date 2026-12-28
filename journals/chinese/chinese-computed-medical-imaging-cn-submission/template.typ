#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"), ("ethics","anonymous_ethics"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let a=if meta.is_blind{()}else{meta.authors}
  let all=a.map(x=>x.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let eu(u)=all.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let authors(english:false)=a.map(x=>{
    let n=x.at(if english{"name_en"}else{"name"},default:"")
    let nums=x.affiliation_list.map(u=>u.name).filter(u=>u in units and (not english or eu(u)!=none)).dedup().map(idx)
    let mark=if x.at("corresponding",default:false){"*"}else{""}
    if has(n){[#n#if units.len()>1 and nums.len()>0 or mark!=""{super(nums.join(",")+mark)}]}
  }).filter(has).join(if english{", "}else{"，"})
  let addresses(english:false)=units.filter(u=>not english or eu(u)!=none).map(u=>[#if units.len()>1{[#idx(u). ]}#if english{eu(u).name_en}else{u}])
  let mails=a.filter(x=>x.at("corresponding",default:false)).map(x=>x.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:11pt,font:zh-serif,bold:false,a:left,sticky:false,space:6pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left and not bold)
      align(a,c)
    })
  }
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(authors(),size:12pt,a:center,sticky:units.len()>0)
  let u=addresses()
  if u.len()>0{row([(#u.join("；"))],size:10.5pt,a:center,sticky:true)}
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if not meta.is_blind and ((p("funding"),p("author_bio"),p("contact"),p("correspondence")).any(has) or mails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[第一作者简介：#p("author_bio")];parbreak()}
      if has(p("contact")){[第一作者联系方式：#p("contact")];parbreak()}
      if has(p("correspondence")) or mails.len()>0{[通信作者：#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[中图分类号：#p("clc")]}#if has(p("document_code")){h(2em);[文献标志码：#p("document_code")]}],size:10.5pt)
  }
  row(p("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  row(authors(english:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  let ue=addresses(english:true)
  if ue.len()>0{row(emph([(#ue.join("; "))]),font:latin-serif,size:10.5pt,a:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading:it=>block(width:100%,above:6pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.8em)}#it.body])
  show:oni-figures
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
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
  if has(p("ethics")){row([#strong[伦理声明：]#p("ethics")])}
  if has(p("conflict")){row([#strong[利益冲突：]#p("conflict")])}
  if not meta.is_blind{
    if has(p("author_contribution")){row([#strong[作者贡献：]#p("author_contribution")])}
    if has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,bold:true,size:12pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
  if has(s("figures")){s("figures")}
}
