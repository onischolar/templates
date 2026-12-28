#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let kind=p("article_type",default:"research")
  let abstracted=kind in ("research","review","classic")
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(a=>a.name).filter(has).dedup()
  let person(a)={
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let row(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:pos==left)
    align(pos,c)
  })
  row((research:"论文",review:"评述",dynamic:"动态",commentary:"点评",perspective:"观点",debate:"争鸣",classic:"经典永流传").at(kind,default:"论文"),font:zh-strong,size:11pt)
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if authors.len()>0{row(authors.map(person).join("，"),size:12pt,pos:center,below:8pt)}
  if units.len()>0{
    row(units.enumerate().map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#u]).join(linebreak()),size:10.5pt,below:8pt)
  }
  let contacts=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:none)))
  if contacts.len()>0{row([\* 通讯作者，E-mail：#contacts.map(a=>a.email).join("；")],size:10.5pt)}
  if signed and has(p("funding")){row(p("funding"),size:10.5pt)}
  if abstracted and has(s("abstract")){row([#strong[摘要]　#s("abstract")],size:12pt)}
  if abstracted and meta.keywords_list.len()>0{row([#strong[关键词]　#meta.keywords_list.join("，")],size:12pt)}
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:7.6pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  s("body")
  if signed and has(s("acknowledgements")){
    row([致谢],weight:"bold",sticky:true)
    s("acknowledgements")
  }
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
  if has(p("statement")){row([#strong[声明：]#p("statement")])}
  if kind=="review" and signed and has(p("author_bio")){row([#strong[第一作者简介：]#p("author_bio")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,weight:"bold",above:6pt,sticky:true)
    set text(size:10.5pt)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none {manual}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:7.6pt,hanging-indent:2em)
    }else{
      let entries=slots.bib_entries.sorted(key:e=>(if e.at("lang",default:"")=="zh"{0}else{1}, e.at("order",default:e.index)))
      oni-bib-default(mode:"hanging",entries:entries,leading:7.6pt,hanging-indent:2em)
    }
  }
}
