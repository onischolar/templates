#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-serif,..zh-sans)
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let units-of(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let units=authors.map(units-of).flatten().dedup()
  let registry=authors.map(a=>a.affiliation_list).flatten()
  let english-unit(u)={
    let item=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
    if item==none{""}else{item.name_en}
  }
  let frame(c,s:10.5pt,lang:"zh",face:serif)=block(breakable:true,{
    set text(font:face,size:s,lang:lang,top-edge:s,bottom-edge:0pt)
    let gap=3.5pt
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
    c
  })
  let group(en:false)={
    let key=if en{"name_en"}else{"name"}
    let listed=units
    let enabled=authors.filter(a=>a.at(key,default:"")!="")
    if enabled.len()>0{
      align(center,frame(enabled.map(a=>{
        let connected=units-of(a)
        let marks=connected.dedup().map(u=>str(listed.position(v=>v==u)+1)).join(",")
        [#a.at(key)#if listed.len()>1 and marks!=""{super(marks)}]
      }).join(if en{", "}else{"，"}),s:if en{9pt}else{10pt},lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{serif}))
      for (i,u) in listed.enumerate(){
        let line=if en{english-unit(u)}else{u}
        if line!=none and line!=""{
          align(center,frame([#if listed.len()>1{[#(i+1). ]}#line],s:9pt,lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{serif}))
        }
      }
    }
  }
  let s(k)=slots.at(k,default:[])
  let note=true in (has("funding"),has("author-bios"),g("corresponding_note")!="")
  let firstnotes=if not blind and note{
    set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
    line(length:35mm,stroke:.4pt)
    if has("funding"){[#strong[基金项目：]#s("funding")];parbreak()}
    if g("corresponding_note")!=""{[#strong[通信作者：]#g("corresponding_note")];parbreak()}
    if has("author-bios"){s("author-bios")}
  }
  let abstract(k)={
    show regex("(目的|方法|结果|结论)[：:]"):it=>strong(it)
    show regex("\b(Objective[s]?|Methods?|Results?|Conclusions?)[：:]"):it=>strong(it)
    s(k)
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,y:24mm),numbering:none)
  set text(font:serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:22pt,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let fs=if it.level==1{12pt}else if it.level==2{10.5pt}else{9pt}
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    block(sticky:true,above:if it.level==1{11pt}else{7pt},below:4.5pt,text(font:sans,size:fs,top-edge:fs,weight:"bold",[
      #if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}#it.body
    ]))
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set figure.caption(separator:h(.7em))
  show figure.where(kind:table):set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,size:9.5pt)[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
      }
      c
    }
    f
  }
  show figure.where(kind:table):f=>{
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(c=>c.func()==table.hline){
        let trans=if bilingual{
          table.cell(colspan:row.children.len(),inset:0pt,context if here().page()==f.location().page(){
            show block.where(above:.35em):it=>if it.body.func()!=align{
              context align(center,text(font:latin-serif,size:9.5pt,weight:"bold")[Table #f.caption.counter.display(f.caption.numbering) #it.body])
            }
            parts.last()
          })
        }else{table.cell(colspan:row.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(trans,table.hline(stroke:.75pt),..row.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    f
  }
  show footnote.entry:set par(first-line-indent:0pt)
  align(center,frame(text(font:sans,weight:"bold",meta.title),s:19pt,lang:"en"))
  v(7pt);group()
  v(8pt)
  if has("abstract"){frame([#strong[摘要：]#abstract("abstract")],s:10.5pt)}
  if meta.keywords_list.len()>0{frame([#strong[关键词：]#meta.keywords_list.join("；")],s:10.5pt)}
  if g("title_en")!="" or has("abstract-en"){
    v(10pt)
    if g("title_en")!=""{align(center,frame(text(weight:"bold",g("title_en")),s:15pt,lang:"en"))}
    group(en:true)
    v(7pt)
    if has("abstract-en"){frame([#strong[Abstract: ]#abstract("abstract-en")],s:10.5pt,lang:"en")}
    if meta.keywords_en_list.len()>0{frame([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],s:10.5pt,lang:"en")}
  }
  if not blind and note{place(bottom,float:true,clearance:7pt,block(width:100%,firstnotes))}
  v(8pt)
  slots.body
  if not blind and has("acknowledgements"){heading([致谢],numbering:none);s("acknowledgements")}
  if s("bibliography") not in (none,[]){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
  if has("appendix"){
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
  if g("graphical_summary")!="" or s("graphical-abstract") not in (none,[]){
    pagebreak(weak:true)
    heading([Graphical Abstract],numbering:none)
    if g("graphical_summary")!=""{frame(g("graphical_summary"),lang:"en")}
    set figure(numbering:none)
    if s("graphical-abstract") not in (none,[]){s("graphical-abstract")}
  }
}
