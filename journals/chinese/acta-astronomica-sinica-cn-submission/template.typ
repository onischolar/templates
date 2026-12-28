#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let a=if meta.is_blind{()}else{meta.authors}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let song=(latin-serif,zh-serif).flatten()
 let hei=(latin-serif.slice(0,2),zh-sans).flatten()
 let fang=(latin-serif.slice(0,2),zh-fangsong).flatten()
 let units=a.map(p=>p.affiliation_list).flatten()
 let keys=units.map(u=>u.name).filter(ok).dedup()
 let tx(k)=units.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(ok)
 let span(sz,v,font:song,bold:false)=text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},v)
 let field(k,v,stick:false)=if ok(v){block(width:100%,sticky:stick,above:2.5pt,below:4.7pt,[#k#h(.65em)#v])}
 let center-line(sz,v,font:song,bold:false,gap:5pt)=block(width:100%,sticky:true,below:gap,align(center,span(sz,v,font:font,bold:bold)))
 let profiles(en:false)={
  let key=if en{"name_en"}else{"name"}
  let people=a.filter(p=>ok(p.at(key,default:none)))
  if people.len()>0{
   let relevant=people.map(p=>p.affiliation_list).flatten().map(u=>u.name).dedup()
   let raised=keys.len()>1
   let all-names=people.map(p=>{
    let ids=p.affiliation_list.map(u=>u.name).filter(u=>u in keys and (not en or tx(u)!=none)).dedup()
    [#p.at(key)#if raised and ids.len()>0{super(ids.map(u=>str(keys.position(k=>k==u)+1)).join(", "))}]
   }).join(if en{"  "}else{"　　"})
   center-line(if en{10.5pt}else{14pt},all-names,font:if en{latin-serif}else{fang})
   let addresses=keys.enumerate().map(((i,k))=>{
    let u=if en{tx(k)}else{k}
    if k in relevant and ok(u){
     let val=[#if raised{str(i+1);h(.5em)}#u]
     if en{emph(val)}else{[(#val)]}
    }
   }).filter(ok)
   if addresses.len()>0{center-line(if en{7.5pt}else{9pt},addresses.join(linebreak()),font:if en{latin-serif}else{fang})}
  }
 }
 let cover-footfall(n)=[]
 let author-foot=if a.len()>0{
  let f=m("funding")
  let c=m("correspondence")
  let rows=((text("*"),f),([],c)).filter(((_,v))=>ok(v))
  if rows.len()>0{
   footnote(numbering:cover-footfall,rows.map(((mark,v))=>[#if mark!=[]{strong(mark);h(.4em)}#v]).join(linebreak()))
  }
 }
 show:oni-academic-defaults
 set document(title:meta.title,author:a.map(p=>p.name))
 set page(
  paper:"us-letter",margin:(left:72pt,right:612pt-72pt-140mm,top:100pt,bottom:792pt-100pt-210mm),
  header-ascent:10pt,footer-descent:27pt,
  header:context{
   set align(left)
   set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
   let p=here().page()
   let vol=m("publication_volume")
   let issue=m("publication_issue")
   let vol-zh=if ok(vol){[第 #vol 卷]}
   let issue-zh=if ok(issue){[第 #issue 期]}
   let issue-en=if ok(issue){[No. #issue]}
   let vol-en=if ok(vol){[Vol. #vol]}
   let journal=[天　文　学　报]
   let head=m("short_title")
   let lead=if a.len()==0{none}else if a.len()>1{a.first().name+"等："}else{a.first().name+"："}
   let middle=if p>1 and calc.odd(p) and ok(head){[#lead#head]}else{journal}
   if p==1{move(dy:14pt,[
    #grid(columns:(1fr,2fr,1fr),align:(left,center,right),row-gutter:3.6pt,
     [#vol-zh#if ok(vol) and ok(issue){h(.4em)}#issue-zh],journal,
     [#vol-en#if ok(vol) and ok(issue){h(.4em)}#issue-en],
     m("publication_month_zh"),[ACTA ASTRONOMICA SINICA],m("publication_month_en")
    )
    #v(1pt)#line(length:100%,stroke:.6pt)
   ])}else{
    grid(columns:(1fr,2.5fr,1fr),align:(left,center,right),vol-zh,middle,issue-zh)
    v(1.35mm);line(length:100%,stroke:.63pt)
   }
  },
  footer:context{
   let code=m("article_number")
   align(center,span(9pt,[#if ok(code){code+"-"}#counter(page).display("1")]))
  }
 )
 set text(font:song,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(justify:true,first-line-indent:(amount:7.5mm,all:true),leading:4.6pt,spacing:4.6pt)
 set heading(numbering:(..args)=>args.pos().map(str).join("."))
 show heading:it=>context{
  let n=if it.numbering!=none and it.level<=3{counter(heading).display(it.numbering)}else{none}
  let fs=if it.level==1{14pt}else{10.5pt}
  set par(first-line-indent:0pt)
  block(width:100%,sticky:true,above:if it.level<=2{7.5pt}else{2pt},below:if it.level==1{5pt}else{2.5pt},
   span(fs,[#if n!=none{n;h(.55em)}#it.body],font:if it.level<=2{hei}else{song},bold:it.level<=2))
 }
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:23%,stroke:.45pt))
 show footnote.entry:set text(font:song,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
 show figure.caption.where(kind:image):set text(font:song,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show figure.caption.where(kind:table):set text(font:hei,size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold")
 show figure.caption.where(position:top):c=>block(sticky:true,c)
 set table(stroke:none,inset:(x:3pt,y:2.7pt))
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(k=>k.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..h.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 show table:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:3.9pt,spacing:3.9pt)
 {
  set par(first-line-indent:0pt,justify:false,leading:4.6pt,spacing:4.6pt)
  v(13pt)
  if ok(m("doi")){block(width:100%,sticky:true,below:4pt,span(9pt,[doi: #m("doi")]))}
  v(if ok(m("doi")){19pt}else{31pt})
  center-line(22pt,[#meta.title#if a.len()>0 and ok(m("funding")){super(text("*"))}#author-foot],font:hei,bold:true,gap:9pt)
  profiles()
  block(width:100%,inset:(x:24.9pt),[
   #set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
   #set par(justify:true,first-line-indent:0pt,leading:6.1pt,spacing:6.1pt)
   #field(span(12pt,[摘要],font:hei,bold:true),s("abstract"))
   #if meta.keywords_list.len()>0{field(span(9pt,[关键词],font:hei,bold:true),meta.keywords_list.join("，"))}
   #if ok(m("clc")) or ok(m("document_code")){
    field([],[
     #if ok(m("clc")){span(9pt,[中图分类号：],font:hei,bold:true);m("clc")}
     #if ok(m("document_code")){h(.8em);span(9pt,[文献标志码：],font:hei,bold:true);m("document_code")}
    ])
   }
  ])
 }
 slots.body
 if a.len()>0 and ok(s("acknowledgements")){field(span(10.5pt,[致谢],font:hei,bold:true),s("acknowledgements"))}
 if ok(s("bibliography")){
  block(width:100%,sticky:true,above:14pt,below:5pt,align(center,span(10.5pt,[参考文献],font:hei,bold:true)))
  set text(font:song,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt)
  s("bibliography")
 }
 {
  set text(font:latin-serif,lang:"en",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt)
  if ok(m("title_en")){v(6pt);center-line(14.4pt,m("title_en"),font:latin-serif,bold:true,gap:8pt)}
  profiles(en:true)
  field(smallcaps[Abstract],s("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Key words",meta.keywords_en_list.join(", "))}
 }
 let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
 if ok(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
}
