#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let face=zh-serif+latin-serif
  let sans=zh-sans+latin-serif
  let size=10.5pt
  let pitch=18.1pt
  let lead=pitch - size
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let foot=context align(center, text(font:latin-serif,size:10.5pt,[
    #counter(page).get().first()/#counter(page).final().first()
  ]))
  set page(paper:"a4",margin:1in,header:none,footer:foot,footer-descent:.45in)
  set text(font:face,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let plain(c,weight:"regular",font:face,fs:size,where:left)=block(width:100%,{
    set text(font:font,weight:weight,size:fs,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
    align(where,c)
  })
  plain([中学篇稿件],where:right)
  block(above:8pt,below:10pt,sticky:true,plain(meta.title,font:sans,weight:"bold",fs:16pt,where:center))
  if s("abstract")!=[]{plain([#text(font:sans,weight:"bold")[【摘 要】]#s("abstract")])}
  if meta.keywords_list.len()>0{plain([#text(font:sans,weight:"bold")[【关键词】]#meta.keywords_list.join("；")])}
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if ns.len()==1{numbering("一、",ns.last())}
    else if ns.len()==2{numbering("1.",ns.last())}
    else if ns.len()==3{numbering("（1）",ns.last())}
    else{numbering("①",ns.last())}
  })
  show heading:h=>block(width:100%,sticky:true,above:lead,below:lead,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    text(font:sans,size:size,weight:"bold",h)
  })
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5.25pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    set text(size:size)
    c
  }))
  set table(stroke:.45pt,align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show table:set text(size:size)
  set footnote.entry(separator:line(length:34mm,stroke:.4pt),clearance:9pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  s("body")
  if slots.at("bib_entries",default:()).len()>0 or s("bibliography") not in ([],none){
    block(sticky:true,above:lead,below:lead,plain([参考文献],font:sans,weight:"bold",where:left))
    let entries=slots.at("bib_entries",default:())
    if entries.len()>0 {
      set text(size:size)
      render-bib(slots.at("bib_manual", default: none),size:size,leading:lead,entry-spacing:lead)
      oni-bib-default(mode:"hanging",entries:entries.filter(e=>e.lang!="zh")+entries.filter(e=>e.lang=="zh"),leading:lead,entry-spacing:lead)
    }else{render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead)}
  }
  if s("appendix")!=[]{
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
  if not meta.is_blind{
    if g("project")!=""{plain([#strong[课题信息：]#g("project")])}
    if s("acknowledgements")!=[]{plain([#strong[致谢：]#s("acknowledgements")])}
    if authors.len()>0{
      pagebreak(weak:true)
      plain([作者信息页（注：标有#text("*")条目为必填信息）],font:sans,weight:"bold",where:left)
      plain([#text("*")目标期刊：中学篇])
      plain([#text("*")稿件标题：#meta.title])
      let details=g("author_details").split("\n").map(l=>l.split("｜"))
      for (i,a) in authors.enumerate(){
        let dt=details.find(row=>row.first(default:"")==a.name)
        let extra(j,k)=if dt!=none and dt.at(j,default:"")!=""{dt.at(j)}else{a.at(k,default:"")}
        block(above:10.5pt,{
          plain([#text("*")第#numbering("一",i+1)作者：#a.name])
          plain([#text("*")工作单位：#a.affiliation_list.map(u=>u.name).join("；")])
          plain([#text("*")邮编：#extra(1,"postcode")])
          plain([#text("*")手机：#extra(2,"phone")])
          plain([#text("*")电子信箱：#extra(3,"email")])
          plain([作者简介：#extra(4,"bio")])
        })
      }
    }
  }
}
