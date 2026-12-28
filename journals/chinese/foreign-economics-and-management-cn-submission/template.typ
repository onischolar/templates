#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let cn=zh-serif+latin-serif
  let head=zh-sans+latin-serif
  let a=if meta.is_blind{()}else{meta.authors}
  let units-in(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x!="").dedup()
  let size=10.5pt
  let pitch=15.75pt
  let style(body,size:10.5pt,font:cn,weight:"regular")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    text(font:font,size:size,weight:weight,body)
  }))
  let inline-field(label,body)=block(width:100%,{
    set par(first-line-indent:0pt)
    [#strong(label)#body]
  })
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center,
    footer-descent:3mm,header:counter(footnote).update(0))
  set text(font:cn,size:size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - size,spacing:pitch - size,justify:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set heading(numbering:(..args)=>{
    let p=args.pos();let n=p.last()
    if p.len()==1{numbering("一、",n)}else if p.len()==2{numbering("（一）",n)}
    else if p.len()==3{numbering("1.",n)}else{numbering("（1）",n)}
  })
  show heading:set text(font:head,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt)
  show heading:set block(above:7pt,below:5pt,sticky:true)
  set math.equation(numbering:"(1)",number-align:right)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set text(font:head,size:9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,inset:(x:3pt,y:4pt),align:center)
  show table:set text(size:9pt)
  show table:t=>{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt)))
    }else{t}
  }
  let title-line()={
    style(meta.title,size:14pt,weight:"bold")
    if get("subtitle")!=""{v(7pt);style([——#get("subtitle")],size:12pt,weight:"bold")}
  }
  let en-title()=if get("title_en")!=""{style([#get("title_en")#if get("subtitle_en")!=""{[: #get("subtitle_en")]}],size:14pt,font:latin-serif,weight:"bold")}
  let sources(fig,key)=context{
    let n=counter(figure.where(kind:fig.kind)).at(fig.location()).first()
    let v=get(key).split("\n").at(n - 1,default:"")
    if v!=""{block(width:100%,{set text(size:9pt);set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt);[资料来源：#v]})}
  }
  show figure.where(kind:image):f=>{f;sources(f,"figure_sources")}
  show figure.where(kind:table):f=>{f;sources(f,"table_sources")}
  if a.len()>0{
    title-line()
    v(7pt);en-title();v(16pt)
    let units=a.map(units-in).flatten().dedup()
    let registry=a.map(x=>x.at("affiliation_list",default:())).flatten()
    let author(a,name)={
      let ids=units-in(a).map(u=>str(units.position(x=>x==u)+1))
      [#name#if ids.len()>0{super(ids.join(","))}]
    }
    style(a.map(x=>author(x,x.name)).join([，]),size:12pt)
    if units.len()>0{style([（#units.enumerate().map(((i,x))=>[#(i+1). #x]).join([；])）],size:10.5pt)}
    let en=a.filter(x=>x.at("name_en",default:"")!="")
    if en.len()>0{
      v(8pt);style(en.map(x=>author(x,x.name_en)).join([, ]),size:12pt,font:latin-serif)
      for (i,u) in units.enumerate(){
        let r=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
        if r!=none{style([#(i+1). #r.name_en],font:latin-serif)}
      }
    }
    v(16pt); line(length:55mm,stroke:.4pt);v(6pt)
    set text(size:9pt)
    for (key,label) in (("date_received",[收稿日期：]),("funding",[基金项目：]),("biography",[作者简介：]),("word_count",[全文字数：]),("correspondence",[通讯作者联系方式：])){
      if get(key)!=""{inline-field(label,get(key))}
    }
    if "acknowledgements" in slots{inline-field([致谢：],slots.acknowledgements)}
    pagebreak()
  }
  title-line()
  if "abstract" in slots{v(7pt);inline-field([摘 要：],slots.abstract)}
  if meta.keywords_list.len()>0{v(4pt);inline-field([关键词：],meta.keywords_list.join("；"))}
  let clc=if get("clc")==""{"F270"}else{get("clc")}
  v(4pt);inline-field([中图分类号：],[#clc#h(1em)文献标识码：A])
  if "graphical-abstract" in slots{slots.at("graphical-abstract")}
  slots.at("body",default:[])
  if "appendix" in slots{
    let appendix-content = slots.appendix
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
  let bib=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual", default: none)
  if bib.len()>0 or manual not in (none,[],[ ]){
    heading(numbering:none)[参考文献]
    if manual not in (none,[],[ ]){set par(first-line-indent:0pt);manual}
    for (i,e) in bib.enumerate(){
      block(width:100%,below:2.1pt,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        [\[#(i+1)\] #e.body]
      })
    }
  }
  if get("title_en")!="" or "abstract-en" in slots{
    v(11pt)
    en-title()
    if "abstract-en" in slots{v(6pt);inline-field([Abstract: ],slots.at("abstract-en"))}
    if meta.at("keywords_en_list",default:()).len()>0{v(4pt);inline-field([Key Words: ],meta.keywords_en_list.join("; "))}
  }
}
