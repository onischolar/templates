#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  let field(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let zh=zh-serif+latin-serif
  let en=latin-serif+zh-serif
  let black=zh-sans+latin-sans
  let sheet=(paper:"a4",margin:(x:25mm,y:25mm))
  let bare(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let next()=pagebreak(weak:true)
  let center-title(c,font:black,size:18pt)=align(center,block(sticky:true,below:14pt,{
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    text(c,font:font,size:size,weight:"bold")
  }))
  let folio(n)=context align(center,text(counter(page).display(n),font:latin-serif,size:10.5pt))
  show: oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:if meta.is_cjk{zh}else{en},size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  bare({
    v(16mm)
    align(center,image("assets/scnu-mark.jpg",alt:"华南师范大学校徽及中英文校名",width:121mm))
    v(13mm)
    center-title([毕　业　论　文],font:zh,size:32pt)
    v(8mm)
    center-title(meta.title,font:zh,size:22pt)
    v(1fr)
    if not blind{
      let rows=(("学　　院",field("school")),("专　　业",field("major")),("班　　级",field("cohort")),
        ("姓　　名",authors.join("、")),("学　　号",field("student_id")),("指导教师",field("advisor")))
      align(center,block(width:109mm,{
        set text(font:zh,size:16pt)
        set par(first-line-indent:0pt,leading:4pt,justify:false)
        grid(columns:(36mm,1fr),column-gutter:5pt,row-gutter:8pt,align:left+horizon,
          ..rows.map(((label,value))=>(label,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,value)))).flatten())
      }))
    }
    v(20mm)
    center-title([华　南　师　范　大　学],font:zh,size:18pt)
    if field("graduation_date")!=""{
      align(center,text(field("graduation_date"),font:zh,size:14pt))
    }
    v(12mm)
  })
  let heading-number(..xs)={
    let a=xs.pos();let i=a.last()
    if a.len()==1{numbering("一、",i)}
    else if a.len()==2{numbering("（一）",i)}
    else if a.len()==3{numbering("1.",i)}
    else if a.len()==4{numbering("（1）",i)}
    else{numbering("1.1",..a)}
  }
  set heading(numbering:heading-number)
  show heading: it=>if it.level==1 and it.numbering==none {center-title(it.body)}else{
    if it.level==1 {
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
    }
    set text(font:black,size:(16pt,14pt,12pt,12pt).at(it.level - 1,default:12pt))
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(left,block(above:8pt,below:5pt,sticky:true,it))
  }
  let yn(name,en-slot:false)={
    set text(font:if en-slot{en}else{zh},lang:if en-slot{"en"}else{"zh"})
    heading(name,numbering:none,outlined:true)
    if en-slot{slots.at("abstract-en")}else{slots.abstract}
    let keywords=if en-slot{meta.keywords_en_list}else{meta.keywords_list}
    if keywords.len()>0{
      v(8pt)
      par(first-line-indent:2em,[
        #text(if en-slot{[Keywords: ]}else{[关键词　　：]},weight:"bold")#keywords.join(if en-slot{", "}else{"，"})
      ])
    }
  }
  set page(..sheet,header:none,numbering:"I",footer:folio("I"))
  counter(page).update(1)
  let keys=if meta.is_cjk{("abstract","abstract-en")}else{("abstract-en","abstract")}
  for key in keys.filter(k=>k in slots){
    let en-slot=key=="abstract-en"
    yn(if en-slot{[ABSTRACT]}else{[摘　要]},en-slot:en-slot);next()
  }
  context if query(heading).any(h=>h.outlined and h.level<=3){
  center-title([目　录])
  show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
    #set text(font:zh,size:12pt)
    #it.body()#h(.35em)#box(width:1fr,it.fill)#h(.35em)#it.page()
  ]))
  outline(title:none,depth:3,indent:2em)
  next()
  }
  set page(..sheet,numbering:"1",footer:folio("1"),header:align(center,text([华南师范大学本科毕业论文],size:10.5pt,font:zh)))
  counter(page).update(1)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  set figure.caption(separator:h(.5em))
  let by-chapter(c)={
    let n=counter(heading).get().at(0,default:1)
    numbering("1-1",calc.max(n,1),c)
  }
  show figure.where(kind:table):set figure(supplement:[表],numbering:by-chapter)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图],numbering:by-chapter)
  show math.equation.where(block:true):set math.equation(numbering:n=>[(#by-chapter(n))],number-align:right)
  slots.body
  let end(name,c,lead:none)={
    next()
    heading(name,numbering:none,outlined:true)
    if lead!=none{lead}
    c
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]){end([参考文献],render-bib(slots.bibliography,size:12pt))}
  if "appendix" in slots{
    let seq=counter("scnu-appendix")
    let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
    let content={
      show heading.where(level:2): it => par(
        first-line-indent:(amount:2em,all:true),text(it.body,font:zh,size:12pt,weight:"regular"),
      )
      for it in nodes(slots.appendix){
        if it.func()==heading and it.depth==1{
          seq.step()
          context rehead(it,[附录 #seq.display("A")　#it.body],level:2)
        }else{it}
      }
    }
    end([附　录],content)
  }
  if not blind and "acknowledgements" in slots{end([致　谢],slots.acknowledgements)}
}
