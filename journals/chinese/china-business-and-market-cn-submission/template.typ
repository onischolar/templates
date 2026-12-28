#import "/__oni__/bib.typ": render-bib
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
 let front-numbering(n)=[]
 let end-anchor=<zglt-explanatory-note>
 let front-notes=(("基金项目：","funding"),("作者简介：","author_biography")).filter(((_,k))=>named and ok(m(k)))
 let field(k,v)=if ok(v){block(width:100%,above:4pt,below:4pt,[#strong(k)#v])}
 let section(x)=block(sticky:true,above:12pt,below:6pt,strong(x))
 let basis=(latin-serif,zh-serif).flatten()
 let hei=latin-serif.slice(0,2)+zh-sans
 let profiles(en:false)={
  let key=if en{"name_en"}else{"name"}
  let translated(id)=people.map(aff).flatten().filter(u=>u.name==id).map(u=>u.at("name_en",default:none)).find(ok)
  let n=people.filter(a=>ok(a.at(key,default:none)))
  if n.len()>0{
   align(center,n.map(a=>{
    let ids=aff(a).map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.at(key)#if ids.len()>0 and (n.len()>1 or units.len()>1){super(ids.join(","))}]
   }).join(if en{", "}else{"，"}))
   let rows=units.enumerate().map(((i,u))=>{
    let value=if en{translated(u)}else{u}
    if ok(value){[#if n.len()>1 or units.len()>1{str(i+1)+".";h(.25em)}#value]}
   }).filter(ok)
   if rows.len()>0{align(center,if en{[(#rows.join("; "))]}else{[（#rows.join("；")）]})}
  }
 }
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:basis,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
 set footnote.entry(separator:none,clearance:10pt,gap:3pt)
 show footnote.entry:entry=>if entry.note.numbering==front-numbering{
  set text(size:9.5pt,top-edge:9.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  block(above:0pt,below:0pt,{line(length:34mm,stroke:.45pt);v(4pt);entry.note.body})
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
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(1em))
 show figure.caption:set text(size:10.5pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):it=>block(sticky:true,it)
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  align(center,block(sticky:true,below:9pt,[
   #text(font:hei,size:19pt,top-edge:19pt,bottom-edge:0pt,weight:"bold",meta.title)
   #if front-notes.len()>0{footnote(numbering:front-numbering,front-notes.map(((k,v))=>[#strong(k)#m(v)]).join(linebreak()))}
  ]))
  profiles()
  field("摘　要：",s("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
 }
 v(8pt)
 {
  show footnote:n=>context{
   let i=query(selector(end-anchor).before(here(),inclusive:false)).len()+1
   [#metadata(n.body)#end-anchor#super(link(label("zglt-note-"+str(i)),numbering("①",i)))]
  }
  slots.body
  if ok(s("appendix")){{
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
 }
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  if named and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  context{
   let notes=query(end-anchor)
   if notes.len()>0{
    section[注释]
    for (i,n) in notes.enumerate(){
     [#block(width:100%,above:0pt,below:6pt,breakable:true,[#link(n.location(),numbering("①",i+1))#h(.5em)#n.value])#label("zglt-note-"+str(i+1))]
    }
   }
  }
  if (slots.bibliography not in (none,[])){section[参考文献];render-bib(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
  if ok(m("title_en")){align(center,block(sticky:true,above:8pt,below:6pt,text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",m("title_en"))))}
  profiles(en:true)
  field("Abstract: ",s("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
}
