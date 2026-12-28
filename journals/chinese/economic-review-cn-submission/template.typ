#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 set footnote(numbering: page-footnotes("①"))
 let named=not meta.is_blind
 let auths=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let aff(a)=a.at("affiliation_list",default:())
 let rec=auths.map(aff).flatten().filter(u=>ok(u.name))
 let units=rec.map(u=>u.name).dedup()
 let translated(u)=rec.filter(r=>r.name==u).map(u=>u.at("name_en",default:none)).find(ok)
 let authors(en:false)={
  let tag=if en{"name_en"}else{"name"}
  let xs=auths.filter(a=>ok(a.at(tag,default:none)))
  if xs.len()>0{
   align(center,xs.map(a=>{
    let ids=aff(a).map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#a.at(tag)#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
   }).join(if en{", "}else{"，"}))
   let group=units.enumerate().map(((i,u))=>{
    let n=if en{translated(u)}else{u}
    if ok(n){[#if units.len()>1{super(str(i+1));h(.2em)}#n]}
   }).filter(ok)
   if group.len()>0{
    align(center,if en{[(#group.join("; "))]}else{[（#group.join("；")）]})
   }
  }
 }
 let fld(k,v)=if ok(v){block(width:100%,above:4pt,below:4pt,[#strong(k)#v])}
 let section(x)=block(sticky:true,above:12pt,below:6pt,text(font:zh-strong,weight:"bold",x))
 let fund=named and ok(m("funding"))
 set document(title:meta.title,author:auths.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
 set footnote.entry(separator:line(length:34mm,stroke:.45pt),clearance:10pt,gap:3pt)
 show footnote.entry:set text(font:zh-serif,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 set heading(numbering:(..n)=>{
  let xs=n.pos()
  numbering(if xs.len()==1{"一、"}else if xs.len()==2{"（一）"}else if xs.len()==3{"1."}else{"（1）"},xs.last())
 })
 show heading:set par(first-line-indent:0pt)
 show heading:set block(sticky:true,above:9pt,below:6pt)
 show heading:set text(font:zh-strong,weight:"bold")
 set table(stroke:.45pt,inset:(x:4pt,y:3pt))
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(size:10.5pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 show figure.caption:set align(center)
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  align(center,block(sticky:true,below:9pt,[
   #text(font:zh-strong,size:19pt,weight:"bold",meta.title)#if fund{footnote(numbering:i=>"",[基金项目：#m("funding")])}
  ]))
  counter(footnote).update(0)
  if ok(m("subtitle")){align(center,block(sticky:true,below:9pt,text(size:14pt,[——#m("subtitle")])) )}
  authors()
  fld("作者职称：",m("author_titles"))
  fld("摘　要：",s("abstract"))
  if meta.keywords_list.len()>0{fld("关键词：",meta.keywords_list.join("；"))}
 }
 v(8pt)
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
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  if named and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){section[参考文献];(slots.at("bib_manual", default: none));oni-bib-default(mode:"hanging",entries:slots.bib_entries)}
  if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
   v(8pt)
   if ok(m("title_en")){align(center,text(font:latin-serif,size:14pt,weight:"bold",m("title_en")))}
   authors(en:true)
   fld("Abstract: ",s("abstract-en"))
   if meta.keywords_en_list.len()>0{fld("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  if named{fld("作者联系方式：",m("contact"))}
 }
}
