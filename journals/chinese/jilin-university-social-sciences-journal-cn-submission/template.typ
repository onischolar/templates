#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let people=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let aff(a)=a.at("affiliation_list",default:())
 let units=people.map(aff).flatten().map(u=>u.name).filter(ok).dedup()
 let translated(u)=people.map(aff).flatten().filter(r=>r.name==u).map(r=>r.at("name_en",default:none)).find(ok)
 let section(x)=block(sticky:true,above:12pt,below:6pt,strong(x))
 let basis=(latin-serif,zh-serif).flatten()
 let hei=latin-serif.slice(0,2)+zh-sans
 let field(k,v,sticky:false)=if ok(v){block(width:100%,above:4pt,below:4pt,sticky:sticky,[#strong(k)#v])}
 let section(x)=block(sticky:true,above:12pt,below:6pt,strong(x))
 let active=people.len()>0 or ("author_biography","postal_address","postal_address_en","contact_phone","funding").map(m).any(ok)
 let trans(u)=people.map(aff).flatten().filter(r=>r.name==u).map(r=>r.at("name_en",default:none)).find(ok)
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:basis,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:34mm,stroke:.45pt),clearance:10pt,gap:3pt)
 show footnote.entry:entry=>context{
  let anchor=entry.note.location()
  let ordinal=numbering(entry.note.numbering,..counter(footnote).at(anchor))
  set text(font:basis,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  block(width:100%,breakable:true,[#entry.note.body#h(.33em)#link(anchor,ordinal)])
 }
 set heading(numbering:(..n)=>{
  let a=n.pos()
  numbering(if a.len()==1{"一、"}else if a.len()==2{"（一）"}else if a.len()==3{"1."}else{"（1）"},a.last())
 })
 show heading:it=>context{
  set par(first-line-indent:0pt,justify:false)
  let size=if it.level==1{14pt}else{12pt}
  set text(font:hei,size:size,weight:if it.level<=2{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
  block(sticky:true,above:10pt,below:6pt,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.4em)}#it.body])
 }
 set table(stroke:.45pt,inset:(x:4pt,y:3pt))
 show table:set text(font:basis,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(9pt))
 show figure.caption:set text(font:basis,size:9pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):it=>block(sticky:true,it)
 {
  set par(first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:8pt,text(font:hei,size:19pt,top-edge:19pt,bottom-edge:0pt,weight:"bold",meta.title)))
  if ok(m("subtitle")){align(center,block(sticky:true,below:7pt,[——#m("subtitle")]))}
  field("摘　要：",s("abstract"),sticky:meta.keywords_list.len()>0)
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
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
  set par(first-line-indent:0pt,justify:false)
  if named and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[]){section[参考文献];{ {set par(first-line-indent:0pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}}
  if ok(m("title_en")){align(center,block(sticky:true,above:8pt,below:6pt,text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",m("title_en"))))}
  let en-people=people.filter(a=>ok(a.at("name_en",default:none)))
  if en-people.len()>0{
   align(center,block(sticky:true,en-people.map(a=>a.name_en).join(", ")))
   let translated=units.map(trans).filter(ok)
   if translated.len()>0{align(center,block(sticky:true,[(#translated.join("; "))]))}
  }
  if named{field("Correspondence address: ",m("postal_address_en"),sticky:ok(s("abstract-en")))}
  field("Abstract: ",s("abstract-en"),sticky:meta.keywords_en_list.len()>0)
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
 if named and active{
  pagebreak(weak:true)
  set par(first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:12pt,text(font:hei,size:16pt,top-edge:16pt,bottom-edge:0pt,weight:"bold",[作者信息])))
  if people.len()>0{
   field("作者姓名：",people.map(a=>a.name).join("，"))
   if units.len()>0{field("作者单位：",units.join("；"))}
   let email=people.filter(a=>ok(a.at("email",default:none))).map(a=>[#a.name：#a.email])
   if email.len()>0{field("电子信箱：",email.join("；"))}
  }
  field("作者简介：",m("author_biography"))
  field("通信地址及邮编：",m("postal_address"))
  field("联系电话：",m("contact_phone"))
  field("基金项目：",m("funding"))
 }
}
