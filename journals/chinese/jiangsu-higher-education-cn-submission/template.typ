#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
 let ok(x)=x!=none and x!=[] and x!=""
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let a=if meta.is_blind{()}else{meta.authors}
 set document(title:meta.title,author:a.map(x=>x.name))
 let al(x)=x.affiliation_list.filter(u=>ok(u.name))
 let units=a.map(x=>al(x).map(u=>u.name)).flatten().dedup()
 let unit-no(u)=units.position(y=>y==u)+1
 let star=not meta.is_blind and ok(m("funding"))
 let circle(n)=numbering("①",calc.max(1,n - (if star{1}else{0})))
 set footnote(numbering:circle)
 set footnote.entry(indent:0pt,gap:4pt,clearance:8pt,separator:line(length:32%,stroke:.4pt))
 show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 let centerline(b,size:12pt,bold:false,face:zh-serif,below:8pt)=if ok(b){
  block(width:100%,sticky:true,below:below,{
   set par(first-line-indent:0pt,justify:false)
   align(center,text(font:face,size:size,weight:if bold{"bold"}else{"regular"},b))
  })
 }
 let p(l,b)=if ok(b){par([#l#b])}
 centerline([#meta.title#if star{footnote(numbering:"*",[基金项目：#m("funding")])}],size:17pt,bold:true)
 centerline(m("subtitle"),size:14pt)
 if a.len()>0{
  centerline(a.filter(x=>ok(x.name)).map(x=>{
   let u=al(x).map(y=>y.name).dedup()
   [#x.name#if units.len()>1 and u.len()>0{super(u.map(y=>str(unit-no(y))).join(","))}]
  }).join("，"))
 }
 {
  set par(first-line-indent:(amount:2em,all:true))
  p([摘要：],s("abstract"))
  p([关键词：],meta.keywords_list.join("；"))
 }
 set heading(numbering:(..n)=>{
  let v=n.pos()
  numbering(("一、","（一）","1.","（1）").at(calc.min(3,v.len()-1)),v.last())
 })
 show heading:h=>block(sticky:true,width:100%,above:12pt,below:8pt,{
  set par(first-line-indent:0pt,justify:false)
  text(weight:"bold",h)
 })
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 slots.body
 if ok(s("appendix")){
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
 if slots.bibliography not in (none,[],[ ]){
  block(above:10pt,below:5pt,width:100%,sticky:true,{
   set par(first-line-indent:0pt,justify:false)
   [参考文献：]
  })
  {
   set par(first-line-indent:0pt)
   {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:7pt,entry-spacing:7pt)}}
  }
 }
 centerline(m("title_en"),size:14pt,bold:true,face:latin-serif)
 {
  set text(font:latin-serif,lang:"en")
  set par(first-line-indent:0pt)
  p([Abstract: ],s("abstract-en"))
  p([Keywords: ],meta.keywords_en_list.join("; "))
 }
 {
  set par(first-line-indent:0pt,justify:false)
  if units.len()>0{
   let labeled=units.map(u=>[#if units.len()>1{super(str(unit-no(u)))}#u])
   par([（作者单位：#labeled.join("；")）])
  }
  if not meta.is_blind{
   p([作者简介：],m("author_bio"))
   p([联系方式：],m("contact"))
   p([电子邮箱：],a.map(x=>x.at("email",default:none)).filter(ok).dedup().join("；"))
  }
 }
}
