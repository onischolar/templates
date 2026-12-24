#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): set block(above:15.9pt,below:15.9pt)
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let p(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let by(x)=x.affiliation_list.map(u=>u.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(u=>u.name).filter(p).dedup()
 let n(u)=str(units.position(x=>x==u)+1)+"）"
 let words(k)=if p(f(k)){f(k).split("\n")}else{()}
 let keyed(k,key)={
  let v=words(k).find(x=>x.starts-with(key+"="))
  if v!=none{v.slice(key.len()+1)}
 }
 let corr=p(f("corresponding")) and a.any(x=>x.name==f("corresponding"))
 let funded=not meta.is_blind and p(f("funding"))
 let mark(t)=text(font:zh-sans,weight:"bold",t)
 let field(t,x)=if p(x){par([#t#h(.9em)#x])}
 let face=zh-serif
 let center-line(t,font:face,sz:10.5pt,bold:false,below:7pt)=block(width:100%,below:below,sticky:true,{
  set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  align(center,text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},t))
 })
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(width:612pt,height:859pt,margin:(left:55.4pt,right:55.4pt,top:77pt,bottom:63pt),header:none,footer:none,numbering:none,columns:2)
 set columns(gutter:22pt)
 set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:2em,all:true),leading:5.4pt,spacing:5.4pt,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:35%,stroke:.4pt),clearance:6pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let h1=counter("ae-h1")
 let h2=counter("ae-h2")
 let h3=counter("ae-h3")
 let h4=counter("ae-h4")
 show heading:x=>{
  let plain=if x.body.func()==text{x.body.text}else{""}
  if not (x.level==1 and plain=="引言"){
   if x.level==1{h1.step();h2.update(0);h3.update(0);h4.update(0)}
   else if x.level==2{h2.step();h3.update(0);h4.update(0)}
   else if x.level==3{h3.step();h4.update(0)}
   else{h4.step()}
   set par(first-line-indent:if x.level==4{(amount:2em,all:true)}else{0pt},justify:false)
   let sz=if x.level==1{12pt}else{10.5pt}
   let t=if x.level==1 and plain in ("结语","结论"){[结束语]}else{x.body}
   block(width:100%,sticky:true,above:6pt,below:4pt,context{
    let lab=if x.level < 4{numbering("1.1",..(h1.get()+h2.get()+h3.get()).slice(0,x.level))}else{h4.display("1）")}
    text(font:if x.level < 4{zh-sans}else{zh-serif},weight:if x.level < 4{"bold"}else{"regular"},size:sz,top-edge:sz,bottom-edge:0pt,[#lab#h(.9em)#t#if x.level==4{[。]}])
   })
  }
 }
 set math.equation(numbering:"（1）")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 let annotation(v)=if p(v){
  set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt,weight:"regular")
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let d=v.split("；").filter(p).enumerate().map(((i,x))=>[#super(str(i+1)+"）")#x.trim("。")])
  if d.len()>0{block(width:100%,above:3pt,below:3pt,[#d.join([；])。])}
 }
 let cap(x)=context {
  let tab=x.kind==table
  let key=(if tab{"表"}else{"图"})+str(x.counter.get().first())
  let label=[#key#h(.85em)#x.body]
  if not tab{annotation(keyed("figure_notes",key))}
  block(sticky:x.kind == table,width:100%,above:4pt,below:4pt,{
   set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
   align(center,text(font:zh-sans,size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold",label))
  })
  let u=keyed("table_units",key)
  if tab and p(u){align(right,text(font:face,size:8pt,u))}
 }
 show figure.caption:x=>cap(x)
 show figure.where(kind:table):g=>context{
  g
  let key="表"+str(counter(figure.where(kind:table)).get().first())
  annotation(keyed("table_notes",key))
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.2pt,spacing:4.2pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(z=>z.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 let unperiod(t)={
  if t.func()==text{
   if t.text.ends-with(".") or t.text.ends-with("．") or t.text.ends-with("。"){text(t.text.replace(regex("[.．。]$"),""))}else{t}
  }else if t.has("children") and t.children.len()>0{
   t.children.slice(0,-1).join()+unperiod(t.children.last())
  }else{t}
 }
 place(top,scope:"parent",float:true,clearance:0pt,{
 v(22pt)
 center-line([#meta.title#if funded{super("＊")}],font:zh-sans,sz:18pt,bold:true,below:10pt)
 if p(f("subtitle")){center-line([——#f("subtitle")],font:zh-fangsong,sz:16pt,below:10pt)}
 if a.len()>0{
  let names=a.map(x=>[#x.name#if units.len()>1{super(by(x).map(n).join(""))}#if corr and x.name==f("corresponding"){super("†")}]).join("，")
  center-line(names,font:zh-kai,sz:12pt,below:6pt)
 }
 if units.len()>0{
  let names=units.map(u=>[#if units.len()>1{n(u)}#u]).join("；")
  let shared=if p(f("shared_postal")) and p(f("shared_city")){[：#f("shared_postal")，#f("shared_city")]}
  center-line([#names#shared],sz:9pt,below:11pt)
 }
 })
 {
  {
   set text(font:zh-fangsong,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:5.6pt,spacing:5.6pt)
   field(mark([摘　要]),s("abstract"))
   if meta.keywords_list.len()>0{field(mark([关键词]),meta.keywords_list.join("；"))}
   if funded or corr{
    let items=(if funded{[＊#f("funding")]},if corr{[† 通信作者]}).filter(p)
    footnote(numbering:_=>[],items.map(par).join())
    counter(footnote).update(0)
   }
   v(6pt)
   set text(font:latin-serif,lang:"en")
   let en-a=a.filter(x=>p(x.at("name_en",default:none))).map(x=>x.name_en)
   if p(f("title_en")) or en-a.len()>0{par([
    #if p(f("title_en")){strong(f("title_en"))}
    #if p(f("subtitle_en")){strong([: #f("subtitle_en")])}
    #if en-a.len()>0{if p(f("title_en")){text(" // ")};en-a.join(", ")}
   ])}
   field(strong("Abstract"),s("abstract-en"))
   if meta.keywords_en_list.len()>0{field(strong("Keywords"),meta.keywords_en_list.join("; "))}
   if a.len()>0{
    let names=by(a.first()).map(u=>{
     let r=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
     if r!=none{r.name_en}
    }).filter(p).dedup()
    if names.len()>0{
     let label=if a.len()==1{"Author's address"}else if units.len()<=1{"Authors' address"}else{"First-author's address"}
     field(strong(label),names.join("; "))
    }
   }
  }
  v(10pt)
  slots.body
  if p(s("appendix")){heading(level:1,[附录]);s("appendix")}
  if not meta.is_blind and p(s("acknowledgements")){v(15.9pt);text(font:zh-kai,s("acknowledgements"))}
  if slots.at("bibliography",default:none) not in (none,[]){
   heading(level:1,[参考文献])
   set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
   {set par(hanging-indent:16pt);slots.at("bib_manual", default: none)}
   for e in slots.bib_entries{block(width:100%,breakable:true,below:4.5pt,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    pad(left:16pt,par(h(-16pt)+(if e.label!=none{[#e.label#h(.4em)]}else{[]})+unperiod(e.body)))
   })}
  }
 }
}
