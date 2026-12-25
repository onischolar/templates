#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let signed=not meta.is_blind
  let names=if signed {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let priv(k)=if signed {get(k)} else {""}
  let skip()=pagebreak(weak:true)
  let face=latin-serif+zh-serif
  let m=(x:25mm,top:30mm,bottom:23mm)
  let centered(t,z:16pt,f:face)=align(center,text(font:f,size:z,weight:"bold",t))
  let field(k,v)=grid(columns:(104pt,1fr),align:left+bottom,[#k],block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),[#v]))
  let numbered(fmt,how)=context align(how,text(font:latin-serif,size:10.5pt,numbering(fmt,counter(page).get().first())))
  let band=align(center,{text(font:face,lang:"zh",size:9pt,[河南师范大学本科毕业论文]);v(3pt);line(length:100%,stroke:.5pt)})
  let section(t,face:face,listed:true)={
    show heading:set align(center)
    show heading:set text(font:face,size:16pt,weight:"bold")
    heading(level:1,numbering:none,outlined:listed,t)
  }
  let labelbox(t)=block(width:140pt,align(center,t),inset:(x:7pt,y:10pt))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:71pt,top:65pt,bottom:53pt),numbering:none,header-ascent:10mm,footer-descent:4mm)
  set text(font:face,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:1.8em,all:true))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:face,weight:"bold",size:12pt)
  show heading:set block(above:12pt,below:12pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:1):set align(center)
  let chapter-words=("Zero","One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten",
    "Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen","Twenty")
  let chapnum=(..n)=>{
    let a=n.pos()
    if a.len()==1 {[Chapter #chapter-words.at(a.first(),default:str(a.first()))]} else {numbering("1.1",..a)}
  }
  let fig-num(n)=context {
    let c=counter(heading).get().at(0,default:0)
    if c>0 {numbering("1-1",c,n)} else {numbering("1",n)}
  }
  let indexed-number(f)=context {
    let at=f.location()
    let c=counter(heading).at(at).at(0,default:0)
    let n=counter(figure.where(kind:f.kind)).at(at).first()
    let term=if f.kind==table {[Table]} else {[Figure]}
    [#term #if c>0 {numbering("1-1",c,n)} else {numbering("1",n)}]
  }
  let figure-entry(it)=link(it.element.location(),it.indented(indexed-number(it.element),it.inner()))
  show ref: it=>context {
    let f=it.element
    if f!=none and f.func()==figure and f.kind in (image,table) and it.form=="normal" {
      link(f.location(),indexed-number(f))
    } else {it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:fig-num)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:fig-num)
  show figure.caption:set text(font:face,size:10.5pt,lang:"en")
  {
    set text(font:zh-sans,size:15pt,lang:"zh")
    set par(first-line-indent:0pt,justify:false)
    v(95pt)
    pad(left:44pt,grid(columns:(140pt,1fr),gutter:110pt,align:left+top,labelbox([河南师范大学#linebreak()本科毕业论文]),
      pad(top:9pt,[学号：#underline(priv("student_code"))])))
    v(107pt)
    centered(if get("title_zh")=="" {meta.title} else {get("title_zh")},z:20pt)
    v(12pt)
    v(1fr)
    align(center,block(width:348pt,{
      for (k,val) in (([学院名称：],[外国语学院]),([专业名称：],[英语（师范）]),([年级班别：],get("grade")),([姓　　名：],names.join("、")),([指导教师：],priv("advisor"))) {
        field(k,val);v(22pt)
      }
    }))
    if get("date")!="" {v(3pt);align(center,[#get("date")])};v(17pt)
  }
  skip()
  {
    set par(first-line-indent:0pt,justify:false)
    set text(font:face,size:16pt,lang:"en")
    v(99pt)
    centered(meta.title,z:22pt)
    v(73pt)
    align(center,stack(dir:ttb,spacing:16pt,[A Thesis Submitted],[to Faculty of International Studies of],
      [Henan Normal University],[in Partial Fulfillment of the Requirements],[for the Degree of Bachelor of Arts]))
    v(45pt)
    if signed {
      let author=if priv("author_en")=="" {names.join(", ")} else {priv("author_en")}
      align(center,stack(dir:ttb,spacing:10pt,[By],author,[Supervisor: #get("advisor_en")]))
    }
    if get("date_en")!="" {v(21pt);align(center,[#get("date_en")])}
  }
  if signed {
    skip()
    set text(lang:"zh")
    set par(first-line-indent:(amount:2em,all:true))
    centered([声　明],f:zh-sans)
    v(67pt)
    if "declaration" in slots {slots.declaration} else {
      [本论文所含内容是在指导教师的指导下，由学生本人通过科学的研究方法获得的。论文所使用数据等无抄袭他人成果情况，学生本人对论文的内容和方法的真实性负全部责任。

      论文经导师审核，同意参加学院组织的本科生毕业论文答辩，并按照答辩意见对论文进行了修改和完善。

      本论文撰写格式符合相关规定，现经导师同意提交学校。论文所提交电子版和打印版一致。]
      v(91pt)
      grid(columns:(1fr,1fr),[学生签名：],[指导教师签名：])
      v(54pt)
      grid(columns:(1fr,1fr),[　年　月　日],[　年　月　日])
    }
  }
  skip()
  set page(margin:m,numbering:"I",header:none,footer:numbered("I",center))
  counter(page).update(1)
  if "abstract-zh" in slots {
    {
      set text(lang:"zh")
      set par(first-line-indent:(amount:2em,all:true))
      section([摘　要],face:zh-sans)
      slots.at("abstract-zh")
      if get("keywords_zh")!="" {v(14pt);text(font:zh-sans,weight:"bold",[关键词：])+get("keywords_zh")}
    }
    skip()
  }
  if "abstract" in slots or "abstract-en" in slots {
    section([Abstract])
    slots.at("abstract",default:[])
    slots.at("abstract-en",default:[])
    let words=meta.at("keywords_en_list",default:())
    if words.len()>0 {v(14pt);[#strong[Key Words:] #words.join("; ")]}
    else if meta.keywords_list.len()>0 {v(14pt);[#strong[Key Words:] #meta.keywords_list.join("; ")]}
    skip()
  }
  section([Table of Contents])
  {
    set par(first-line-indent:0pt,justify:false)
    show outline.entry.where(level:1):set text(weight:"bold")
    outline(title:none,depth:3,indent:1em)
  }
  skip()
  context if query(figure.where(kind:table)).any(f=>f.caption!=none) {
    v(66pt)
    section([List of Tables])
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    show outline.entry:figure-entry
    outline(title:none,target:figure.where(kind:table))
    skip()
  }
  context if query(figure.where(kind:image)).any(f=>f.caption!=none) {
    v(91pt)
    section([List of Figures])
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    show outline.entry:figure-entry
    outline(title:none,target:figure.where(kind:image))
    skip()
  }
  if "symbols" in slots {
    v(98pt)
    section([List of Abbreviations])
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      show table:set table(stroke:.4pt,align:center)
      show table.where(columns:2):t=>{
        let f=t.fields()
        let cells=f.remove("children")
        f.columns=(75mm,85mm)
        table(..f,..cells)
      }
      align(center,block(width:100%,slots.symbols))
    }
    skip()
  }
  set page(numbering:"1",header:band,footer:numbered("1",center))
  counter(page).update(1)
  {
    counter(heading).update(0)
    set heading(numbering:chapnum)
    show heading.where(level:1):it=>{
      if counter(heading).at(it.location()).first()>1 {skip()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      it
    }
    slots.body
  }
  if "conclusion" in slots {let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      skip();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);show heading:set align(center);show heading:set text(font:face,size:16pt,weight:"bold");it}}else{it}
      }
    } else { skip();section([Conclusion]);slots.conclusion }}
  if slots.bibliography not in (none,[],[ ]) {
    skip()
    section([References])
    let es=slots.bib_entries
    let order=es.filter(e=>e.lang!="zh")+es.filter(e=>e.lang=="zh")
    slots.at("bib_manual", default: none)
    oni-bib-default(mode:"hanging",hanging-indent:1.8em,entries:order.enumerate().map(((i,e))=>e+(label:[\[#(i+1)\]])),
      leading:8.7pt,entry-spacing:8.7pt)
  }
  if signed and "acknowledgements" in slots {skip();section([Acknowledgments]);slots.acknowledgements}
  if signed and "publications" in slots {skip();section([大学本科期间发表的学术成果]);slots.publications}
  if "appendix" in slots {
    skip()
    let doc=slots.appendix
    let xs=if doc.func()==[].func(){doc.children}else{(doc,)}
    let k=xs.position(x=>x.func()==heading and x.at("depth",default:x.at("level",default:1))==1)
    if k==none{section([Appendix])}
    else if k>0{let pre=xs.slice(0,k);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};xs=anchor+(xs.at(k),)+pre+xs.slice(k+1)}
    {
      counter(heading).update(0)
      set heading(numbering:(..n)=>{
        let a=n.pos()
        if a.len()==1 {[Appendix #numbering("I",a.first()):]} else {numbering("I.1",..a)}
      })
      xs.join()
    }
  }
}
