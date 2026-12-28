#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): set block(above:15pt,below:15pt)
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let p(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let own(x)=x.affiliation_list.map(z=>z.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let us=raw.map(z=>z.name).filter(p).dedup()
 let n(v)=str(us.position(u=>u==v)+1)
 let tr(v)={
  let r=raw.find(u=>u.name==v and p(u.at("name_en",default:none)))
  if r!=none{r.name_en}
 }
 let mark(x,en:false)={
  let ns=own(x).filter(u=>u in us and (not en or p(tr(u))))
  if ns.len()>0{super(ns.map(n).join(","))}
 }
 let field(tag,v)=if p(v){par([#tag#v])}
 let note(tag,v)=if p(v){
  set text(font:zh-fangsong,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  field(tag,v)
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",columns:2,margin:(x:14mm,y:22mm),header:none,footer:none,numbering:none)
 set columns(gutter:21.25pt)
 set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
 set heading(numbering:"1.1")
 show heading:h=>{
  set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  block(width:100%,sticky:true,above:4.5pt,below:4.5pt,text(font:if h.level==1{zh-sans}else{zh-serif},weight:if h.level==1{"bold"}else{"regular"},h))
 }
 set footnote(numbering:"①")
 show footnote.entry:set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 set math.equation(numbering:"(1)")
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 set figure.caption(separator:[#h(.63em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-sans,weight:"bold",size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 set table(align:center,stroke:none,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>context {
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   let current=counter(figure.where(kind:table)).get()
   let count=current.at(0,default:1)
   let start=label("mp-table-head-"+str(count))
   let more=table.cell(colspan:h.children.len(),inset:0pt,align:right,{
    [#metadata(none)#start]
    context {
     let first=query(start).at(0,default:none)
     if first!=none and here().page()>first.location().page(){text(font:zh-sans,[续表 #count])}
    }
   })
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(repeat:true,more,table.hline(stroke:.7pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 let front={
 {
  set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
  align(center,block(sticky:true,below:17pt,text(font:zh-serif,size:22pt,top-edge:22pt,bottom-edge:0pt,weight:"bold",[#meta.title#if not meta.is_blind and p(f("funding")){super("*")}])))
  if a.len()>0{
   align(center,block(below:14pt,text(font:zh-kai,size:12pt,top-edge:12pt,bottom-edge:0pt,a.map(x=>[#x.name#mark(x)]).join("　"))))
  }
  if not meta.is_blind{
   note("*基金项目：",f("funding"))
   for u in us{note(n(u)+". ",u)}
   note("作者简介：",f("bio"))
   note("通信作者：",f("corresponding_zh"))
  }
 }
 pad(x:21pt,{
  set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:true),leading:6pt,spacing:6pt,justify:true)
  v(11pt)
  field(text(font:zh-sans,weight:"bold",[摘要：]),s("abstract"))
  if meta.keywords_list.len()>0{field(text(font:zh-sans,weight:"bold",[关键词：]),meta.keywords_list.join("，"))}
  v(8pt)
  set text(font:latin-serif,lang:"en")
  set par(first-line-indent:0pt)
  let en=a.filter(x=>p(x.at("name_en",default:none)))
  let ens=en.map(own).flatten().dedup()
  let t=f("title_en")
  let row=(
   if p(t){strong(t)},
   if en.len()>0{en.map(x=>[#x.name_en#mark(x,en:true)]).join(", ")},
   if ens.len()>0{us.filter(u=>u in ens and p(tr(u))).map(u=>n(u)+". "+tr(u)).join("; ")}
  ).filter(p)
  if row.len()>0{par(row.join([ #h(.3em)]))}
  field(strong("Abstract: "),s("abstract-en"))
  if meta.keywords_en_list.len()>0{field(strong("Key Words: "),meta.keywords_en_list.join(", "))}
 })
 v(15pt)
 }
 place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
 {
  slots.body
  if p(s("appendix")){{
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
  if not meta.is_blind and p(s("acknowledgements")){s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
   block(sticky:true,above:4.5pt,below:4.5pt,align(center,text(font:zh-sans,weight:"bold",size:9pt,top-edge:9pt,bottom-edge:0pt,[参 考 文 献])))
   set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
   manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,hanging-indent:14pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if not meta.is_blind{
   let info=(if p(f("contact")){[通信地址：#f("contact")]},if p(f("postal")){[邮编：#f("postal")]},if p(f("phone")){[电话：#f("phone")]},if p(f("email")){[电子信箱：#f("email")]}).filter(p)
   if info.len()>0{note("",info.join([；]))}
  }
 }
}
