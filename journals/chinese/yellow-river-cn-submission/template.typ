#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 set page(paper:"a4",margin:(x:89.85pt,y:63.8pt),header-ascent:0pt,header:place(top+left,dy:54.9pt,line(length:100%,stroke:.75pt)),footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
 let kai=zh-kai.slice(3)+zh-kai.slice(0,3)
 let f(v,z,font:zh-serif,bold:false)=text(font:font,size:z,top-edge:z,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},v)
 let black(x,z:9pt)=f(x,z,font:zh-sans,bold:true)
 let ok(x)=x!=none and x!="" and x!=[]
 let m(x)=meta.at(x,default:none)
 let s(x)=slots.at(x,default:[])
 let people=if meta.is_blind{()}else{meta.authors}
 let ulist(a)=a.affiliation_list.filter(u=>ok(u.name))
 let units=people.map(ulist).flatten().map(u=>u.name).dedup()
 let n(u)=units.position(x=>x==u)+1
 let trans(u)={
  let x=people.map(ulist).flatten().find(a=>a.name==u and ok(a.at("name_en",default:none)))
  if x!=none{x.name_en}
 }
 let mark(a,en:false)={
  let us=ulist(a).map(x=>x.name).dedup().filter(u=>not en or trans(u)!=none)
  if units.len()>1 and us.len()>0{super(us.map(x=>str(n(x))).join(","))}
 }
 let mid(x,below:4pt)=if ok(x){
  block(width:100%,below:below,sticky:true,{
   set par(first-line-indent:0pt,justify:false)
   align(center,x)
  })
 }
 let row(k,x,font:zh-serif,en:false)=if ok(x){
  set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
  par([#if en{f(k,9pt,font:latin-serif,bold:true)}else{black(k)}#f(x,9pt,font:font)])
 }
 let badge(k)=if ok(m(k)){[#black(if k=="clc"{[中图分类号：]}else if k=="document_code"{[文献标志码：]}else{[doi：]})#f(m(k),9pt)]}
 set footnote(numbering:n=>numbering("①",n))
 set footnote.entry(separator:line(length:31%,stroke:.38pt),indent:0pt)
 show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 context {
 let first=query(heading.where(level:1)).at(0,default:none)
 let intro=first!=none and first.body==[引言]
 set heading(numbering:(..ns)=>{
  let x=ns.pos()
  ((x.first() - (if intro{1}else{0}),)+x.slice(1)).map(str).join(".")
 })
 show heading:it=>block(width:100%,sticky:true,above:7.8pt,below:7.8pt,{
  set par(first-line-indent:0pt,justify:false)
  black(it,z:if it.level==1{12pt}else{10.5pt})
 })
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if f.placement!=none or (t!=none and t.children.len()<=1+t.columns.len()*3){f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
 }
 set figure.caption(separator:h(1em))
 show figure.caption:set text(font:zh-sans,size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
 show figure.caption.where(position:top):set block(sticky:true)
 set table(inset:(x:3pt,y:2.5pt))
 show table.cell:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
 let cleared=(x,y)=>none
 show table:t=>if t.stroke==cleared{t}else{context{
  let start=here().page()
  let h=t.children.find(x=>x.func()==table.header)
  if h!=none and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
   let recap=context {
    if here().page()>start{
     let fs=query(figure.where(kind:table)).filter(f=>f.location().page()<=start)
     if fs.len()>0{
      let f=fs.last()
      let k=counter(figure.where(kind:table)).at(f.location()).first()
      pad(bottom:3pt,align(center,black([表#k（续）])))
     }
    }
   }
   let head=table.header(repeat:true,table.cell(colspan:t.columns.len(),inset:0pt,recap),table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt))
   table(columns:t.columns,align:t.align,inset:t.inset,stroke:cleared,..t.children.map(c=>if c==h{head}else{c}),table.hline(stroke:.8pt))
  }else{t}
 }}
 mid(black(meta.title,z:18pt),below:8pt)
 if people.len()>0{
  mid(f(people.map(a=>[#a.name#mark(a)]).join("，"),12pt,font:kai))
  if units.len()>0{
   mid(f([（#units.map(u=>[#if units.len()>1{[#n(u).]}#u]).join("；")）],9pt),below:7pt)
  }
 }
 row([摘　要：],s("abstract"),font:zh-fangsong)
 row([关键词：],meta.keywords_list.join("；"),font:zh-fangsong)
 let b=(badge("clc"),badge("document_code"),if not meta.is_blind{badge("doi")}).filter(ok)
 if b.len()>0{
  set par(first-line-indent:0pt)
  par(b.join(h(1.25em)))
 }
 if not meta.is_blind{row([引用格式：],m("preferred_citation"))}
 if ok(m("title_en")){v(8pt);mid(f(m("title_en"),14pt,font:latin-serif,bold:true))}
 let en=people.filter(a=>ok(a.at("name_en",default:none)))
 if en.len()>0{
  mid(f(en.map(a=>[#a.name_en#mark(a,en:true)]).join(", "),10.5pt,font:latin-serif))
  let eu=en.map(ulist).flatten().map(x=>x.name).dedup()
  let rs=units.filter(u=>u in eu and trans(u)!=none).map(u=>[#if units.len()>1{[#n(u). ]}#trans(u)])
  if rs.len()>0{mid(f([( #rs.join("; ") )],9pt,font:latin-serif))}
 }
 row([Abstract: ],s("abstract-en"),font:latin-serif,en:true)
 row([Key words: ],meta.keywords_en_list.join("; "),font:latin-serif,en:true)
 if ok(s("abstract-en")) or meta.keywords_en_list.len()>0{v(7.8pt)}
 s("body")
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
 if not meta.is_blind and ok(s("acknowledgements")){row([致谢：],s("acknowledgements"),font:kai)}
 if slots.at("bibliography",default:none) not in (none,[]){
  block(sticky:true,above:7.8pt,below:7.8pt,black([参考文献],z:12pt))
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  { {set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,hanging-indent:14pt);slots.at("bib_manual",default:none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:14pt,leading:6.6pt,entry-spacing:6.6pt)}}
 }
 if not meta.is_blind{
  let first=people.at(0,default:none)
  let corr=people.find(a=>a.name==m("corresponding_author_name"))
  let pair(xs)={
   set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
   let present=xs.filter(v=>ok(v.last())).map(((title,content))=>[#black(title)#f(content,9pt)])
   if present.len()>0{par(present.join(h(1.2em)))}
  }
  pair((([收稿日期：],m("received_date")),([修回日期：],m("revised_date"))))
  row([基金项目：],m("funding"))
  row([作者简介：],m("first_author_biography"))
  row([通信作者：],m("corresponding_author_biography"))
  let contact(a,phone,address)={
   pair((([#a.name 联系电话：],m(phone)),([地址：],m(address))))
   row([E-mail: ],a.at("email",default:none))
  }
  if first!=none{contact(first,"first_phone","first_address")}
  if corr!=none and corr!=first{contact(corr,"corresponding_phone","corresponding_address")}
 }
  }
}
