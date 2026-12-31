#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("conflict","anonymous_conflict"),
      ("ethics","anonymous_ethics"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(a=>a.name).filter(has).dedup()
  let en-unit(u)={
    let a=entries.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if a==none {none}else{a.name_en}
  }
  let author(a,en:false)={
    let name=if en {a.name_en}else{a.name}
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#name#if units.len()>1 and ns.len()>0 {super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-list(en:false)=units.enumerate().filter(((i,u))=>not en or has(en-unit(u))).map(((i,u))=>[#if units.len()>1 {str(i+1)+". "}#if en {en-unit(u)}else{u}]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.6pt,spacing:7.6pt,justify:true)
  set footnote(numbering:"1)")
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt,justify:false)
  let row(c,font:zh-serif,weight:"regular",where:left,above:0pt,below:5.25pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,weight:weight)
    set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt,justify:where==left)
    align(where,c)
  })
  let notes=()
  if has(p("funding")){notes.push([基金项目：#p("funding")])}
  if has(p("correspondence")){notes.push([通信作者：#p("correspondence")])}
  if has(p("author_bio")){notes.push([第一作者简介：#p("author_bio")])}
  row([#meta.title#if named and notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],weight:"bold",where:center,sticky:true)
  if named and notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(authors.map(a=>author(a)).join("　"),where:center)}
  if units.len()>0 {row(unit-list(),where:center)}
  if has(s("abstract")){row([#strong[摘 要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")){row([中图分类号：#p("clc")])}
  if has(p("trial_registration")) {row([临床试验注册号：#p("trial_registration")])}
  if has(p("report_type")) {row([报告类型：#p("report_type")])}
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    {
      set text(font:latin-serif,lang:"en")
      if has(p("title_en")){row(p("title_en"),font:latin-serif,weight:"bold",where:center,sticky:true)}
      let ea=authors.filter(a=>has(a.at("name_en",default:none)))
      if ea.len()>0 {row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,where:center)}
      if units.any(u=>has(en-unit(u))){row(unit-list(en:true),font:latin-serif,where:center)}
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
      if has(p("trial_registration")){row([Trial registration: #p("trial_registration")],font:latin-serif)}
    }
  }
  set heading(numbering:"1.1.1.1",supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  show heading.where(level:5):set heading(numbering:none)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.6pt)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:7.6pt,justify:false)
  s("body")
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢（Acknowledgements）];s("acknowledgements")}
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
  if named and has(p("contribution")){heading(numbering:none)[作者贡献（Authors Contribution）];p("contribution")}
  if has(p("conflict")){heading(numbering:none)[利益冲突声明（Conflict of Interests）];p("conflict")}
  if has(p("ethics")){
    if p("ethics_type",default:"human")=="animal" {heading(numbering:none)[伦理批准和动物权利声明（Ethics Approval and Animal Right）]}
    else {heading(numbering:none)[伦理批准和知情同意（Ethics Approval and Patient Consent）]}
    p("ethics")
  }
  if has(p("trial_registration")){row([注册机构及注册号：#p("trial_registration")])}
  if has(p("ai_disclosure")){heading(numbering:none)[AI辅助技术声明（AI Disclosure）];p("ai_disclosure")}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],weight:"bold",where:center,above:5.25pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:7.6pt,hanging-indent:2em)
  }
  // Native custom slots keep labels and cross-references intact while grouping the submitted illustrations after references.
  s("tables")
  s("figures")
}
