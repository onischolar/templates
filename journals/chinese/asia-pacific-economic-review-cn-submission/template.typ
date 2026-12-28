#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

 show:oni-academic-defaults
 let named=not meta.is_blind
 let people=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let aff(a)=a.at("affiliation_list",default:())
 let units=people.map(aff).flatten().map(u=>u.name).filter(ok).dedup()
 let end-anchor=<ytjj-tail-note>
 let field(k,v,sticky:false)=if ok(v){block(width:100%,above:4pt,below:4pt,sticky:sticky,[#strong(k)#v])}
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
 set footnote.entry(separator:none)
 show footnote.entry:e=>[]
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
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:t=>{
   let h=t.children.at(0,default:none)
   if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
    table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
   }else{t}
  }
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt)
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
  align(center,block(sticky:true,below:8pt,text(font:hei,size:19pt,top-edge:19pt,bottom-edge:0pt,weight:"bold",meta.title)))
  if ok(m("subtitle")){align(center,block(sticky:true,below:7pt,[——#m("subtitle")]))}
  profiles()
  field("摘　要：",s("abstract"),sticky:meta.keywords_list.len()>0)
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  if ok(m("title_en")){align(center,block(sticky:true,above:8pt,below:6pt,text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",m("title_en"))))}
  profiles(en:true)
  field("Abstract: ",s("abstract-en"),sticky:meta.keywords_en_list.len()>0)
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
  if named{
   field("基金项目：",m("funding"))
   field("作者简介：",m("author_biography"))
   field("通信地址及邮编：",m("postal_address"))
   field("联系电话：",m("contact_phone"))
   let email=people.filter(a=>ok(a.at("email",default:none))).map(a=>[#a.name：#a.email])
   if email.len()>0{field("电子邮箱：",email.join("；"))}
  }
 }
 v(8pt)
 {
  show footnote:n=>context{
   let i=query(selector(end-anchor).before(here(),inclusive:false)).len()+1
   [#metadata(n.body)#end-anchor#super(link(label("ytjj-note-"+str(i)),numbering("①",i)))]
  }
  slots.body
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
  if ok(s("appendix")){render-appendix(s("appendix"), bare:{section[附录]})}
 }
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  if named and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  context{
   let notes=query(end-anchor)
   if notes.len()>0{
    section[注释]
    for (i,n) in notes.enumerate(){
     [#block(width:100%,above:0pt,below:6pt,breakable:true,[#link(n.location(),numbering("①",i+1))#h(.5em)#n.value])#label("ytjj-note-"+str(i+1))]
    }
   }
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){section[参考文献];({render-bib(slots.at("bib_manual",default:none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})}
 }
}
