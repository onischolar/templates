#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_use: meta.at("ai_use_blind", default: "")) } else { meta }
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("conflict_of_interest","anonymous_conflict_of_interest"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{4pt}else{0pt},{
      set text(font:zh-serif,size:10.5pt,weight:"regular")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(left,p.note)
    })}
    if p.above{caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if names.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>1{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left and not bold)
      align(a,c)
    })
  }
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(authorline(),size:12pt,font:zh-serif,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{for v in u{row(v,a:center,sticky:true)}}
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if not meta.is_blind{
    if has(f("correspondence")) or mail.len()>0{row([#strong[通信作者：]#f("correspondence")#if mail.len()>0{[ E-mail: #mail.join("; ")]}],size:10.5pt)}
    if has(f("contact")){row([#strong[联系方式：]#f("contact")],size:10.5pt)}
    if has(f("funding")){
      footnote(numbering:_=>[],[#strong[基金项目：]#f("funding")])
      counter(footnote).update(0)
    }
  }
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[【摘要】]#s("abstract")],font:zh-serif)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[【关键词】]#meta.keywords_list.join("；")],font:zh-serif)}
  if has(f("clc")){row([#strong[【中图分类号】]#f("clc")])}
  row(f("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  row(authorline(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{for v in eu{row(v,font:latin-serif,a:center,sticky:true)}}
  if not meta.is_blind{
    let ec=people.filter(a=>a.at("corresponding",default:false) and has(a.at("name_en",default:"")))
    if ec.len()>0{row([Corresponding author: #ec.map(a=>[#a.name_en#if has(a.at("email",default:"")){[; E-mail: #a.email]}]).join("; ")],font:latin-serif,size:9pt,a:center)}
  }
  if has(s("abstract-en")){row([#strong[【Abstract】 ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[【Keywords】 ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if not meta.is_blind and has(f("funding_en")){row([#strong[Funding: ]#f("funding_en")],font:latin-serif,size:9pt)}
  let hnum(..ns)={
    let n=ns.pos()
    numbering("1.1",..n)
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-kai,size:12pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>block(width:100%,above:6pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.7em)}#it.body])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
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
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[志谢：]#s("acknowledgements")],size:10.5pt)}
  if not meta.is_blind and has(f("author_contributions")){row([#strong[作者贡献声明：]#f("author_contributions")],size:10.5pt)}
  if has(f("conflict_of_interest")){row([#strong[利益冲突声明：]#f("conflict_of_interest")],size:10.5pt)}
  if has(f("ai_use")){row([#strong[AI辅助声明：]#f("ai_use")],size:10.5pt)}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献],font:zh-strong,bold:true,size:10.5pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
}
