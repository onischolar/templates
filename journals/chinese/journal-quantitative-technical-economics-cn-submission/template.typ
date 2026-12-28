#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let p=if meta.is_blind{()}else{meta.authors}
  let cn=zh-serif
  let hei=zh-strong
  let base=10.5pt
  let gap=18pt - base
  let membership(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup()
  let units=p.map(a=>membership(a)).flatten().dedup()
  let mid(c,f:cn,z:base)=align(center,block(width:100%,sticky:true,{
    set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:6pt)
    text(font:f,size:z,c)
  }))
  let line(k,v,f:cn,mark:hei)=block(width:100%,{
    set text(font:f)
    set par(first-line-indent:0pt)
    [#h(2em)#text(font:mark,k)#v]
  })
  let correspondence=g("corresponding").split(regex("[;；]"))
  let front-note=if meta.is_blind{""}else{g("author_note")}
  let grant=if meta.is_blind{""}else{g("funding")}
  let a-start(a)=membership(a).dedup().map(u=>str(units.position(x=>x==u)+1))
  let nature=units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join("；")
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:context{counter(footnote).update(0)})
  set document(title:meta.title,author:p.map(a=>a.name))
  set text(font:cn,size:base,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set heading(numbering:(..v)=>{
    let n=v.pos();let i=n.last()
    if n.len()==1{numbering("一、",i)}else if n.len()==2{numbering("（一）",i)}else if n.len()==3{numbering("1.",i)}else{numbering("（1）",i)}
  })
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(font:hei,size:12pt,weight:"regular")
  show heading.where(level:1):set par(leading:12pt,spacing:12pt)
  show heading.where(level:2):set text(font:zh-kai,size:base,weight:"regular")
  show heading.where(level:2):it=>pad(left:21pt,it)
  show heading.where(level:3):set text(font:cn,size:base,weight:"regular")
  show heading.where(level:3):it=>pad(left:21pt,it)
  show heading.where(level:4):set text(font:cn,size:base,weight:"regular")
  set math.equation(numbering:"（1）",number-align:right)
  show figure.caption:set text(font:hei,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:cn,size:9pt)
  mid(meta.title,f:zh-kai,z:16pt)
  if g("subtitle")!=""{v(6pt);mid([——#g("subtitle")],f:zh-fangsong,z:14pt)}
  if p.len()>0{
    v(7pt)
    let author-list=p.map(a=>[#a.name#if a.name in correspondence{super("*")}]).join("　　")
    let note=if front-note!=""{front-note}else if units.len()>0{[#p.map(a=>[#a.name#super(a-start(a).join(","))]).join("；")；#nature]}else{[]}
    let has-star=p.any(a=>a.name in correspondence)
    let marked=if note!=[] or grant!=""{footnote(numbering:_=>if has-star{[]}else{text("*")}, {
      if has-star{text("* ")}
      if note!=[]{note}
      if grant!=""{[　基金项目：#grant]}
    })}else{[]}
    mid([#author-list#marked],f:zh-kai,z:14pt)
    if marked!=[]{counter(footnote).update(0)}
  }
  if s("abstract")!=[]{v(6pt);line([摘要：],s("abstract"),f:zh-fangsong)}
  if meta.keywords_list.len()>0{line([关键词：],meta.keywords_list.join("　　"),f:zh-fangsong)}
  if g("clc")!="" or g("article_no")!=""{
    line([中图分类号：],[#g("clc")　文献标识码：A#if g("article_no")!=""{[　文章编号：#g("article_no")]}],f:zh-fangsong)
  }
  s("body")
  if s("appendix")!=[]{{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if not meta.is_blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
    heading(numbering:none)[参考文献]
    {set text(size:9pt);set par(first-line-indent:0pt,hanging-indent:18pt,leading:4.5pt,spacing:4.5pt,justify:false);slots.at("bib_manual",default:none)}
    for (i,e) in refs.enumerate(){
      block(width:100%,breakable:true,{
        set text(size:9pt)
        set par(first-line-indent:0pt,hanging-indent:18pt,leading:4.5pt,spacing:4.5pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        [#h(2em)#text("["+str(i+1)+"]") #e.body]
      })
    }
  }
  if g("title_en")!="" or s("abstract-en")!=[]{
    pagebreak(weak:true)
    if g("title_en")!=""{mid(g("title_en"),f:latin-serif,z:16pt)}
    let authors=p.filter(a=>a.at("name_en",default:"")!="")
    if authors.len()>0{
      mid(authors.map(a=>[#a.name_en#super(a-start(a).join(","))]).join("　"),f:latin-serif,z:12pt)
    }
    let explicit=g("affiliations_en").split(regex("[;；]")).filter(a=>a!="")
    let eu=if explicit.len()==units.len(){explicit}else{units.map(u=>p.map(a=>a.at("affiliation_list",default:())).flatten().filter(v=>v.at("name",default:"")==u).map(v=>v.at("name_en",default:"")).find(x=>x!="")).map(x=>if x==none{""}else{x})}
    if eu.len()>0{mid([( #eu.enumerate().map(((i,u))=>[#str(i+1). #u]).join("; ") )],f:latin-serif)}
    if s("abstract-en")!=[]{line([Summary: ],s("abstract-en"),f:latin-serif,mark:latin-serif)}
    if meta.keywords_en_list.len()>0{line([Keywords: ],meta.keywords_en_list.join("; "),f:latin-serif,mark:latin-serif)}
    if g("jel")!=""{line([JEL Classification: ],g("jel"),f:latin-serif,mark:latin-serif)}
  }
}
