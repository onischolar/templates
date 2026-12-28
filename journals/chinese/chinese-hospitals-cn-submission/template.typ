#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let units=a.map(x=>x.affiliation_list).flatten()
 let listed=units.map(x=>x.name).filter(x=>x!=none and x!="").dedup()
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let slot(k)=slots.at(k,default:[])
 let tr(v)={
  let e=units.find(u=>u.name==v and present(u.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let N(u)=listed.position(c=>c==u)+1
 let circ(u)=numbering("①",N(u))
 let author-cn=if a.len()>0{
  a.map(x=>{
   let ns=x.affiliation_list.map(v=>v.name).filter(u=>u in listed).dedup()
   [#x.name#if ns.len()>0{super(ns.map(circ).join(","))}]
  }).join("　")
 }
 let en-a=a.filter(x=>present(x.at("name_en",default:none)))
 let first-en=if a.len()>0{
  a.first().affiliation_list.map(u=>tr(u.name)).filter(present).dedup().join("; ")
 }
 let field(label,v)=if present(v){block(above:4pt,below:3pt,[#strong(label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:11pt,weight:"bold",x))
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:zh-serif,size:15pt,lang:"zh",top-edge:15pt,bottom-edge:0pt)
 set par(leading:7.4pt,spacing:7.4pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
 set heading(numbering:"1.1")
 show heading:it=>block(sticky:true,above:8pt,below:6pt,{
  set par(first-line-indent:0pt)
  text(font:zh-sans,size:15pt,top-edge:15pt,bottom-edge:0pt,weight:"bold",it)
 })
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set text(font:zh-serif,size:13.5pt,top-edge:13.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show figure.caption:set align(center)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:10.5pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:16.5pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 let structured(en:false)={
  let tags=if en{("Objective","Methods","Results","Conclusions")}else{("目的","方法","结果","结论")}
  let ks=if en{("aim_en","method_en","result_en","close_en")}else{("aim","method","result","close")}
  let parts=ks.zip(tags).filter(((key,tag))=>present(f(key))).map(((key,tag))=>if en{[#emph(tag) #f(key)]}else{[#tag：#f(key)]})
  if parts.len()>0{parts.join([ ])}else{slot(if en{"abstract-en"}else{"abstract"})}
 }
 {
  set par(leading:7.4pt,spacing:7.4pt,first-line-indent:0pt,justify:false)
  full-title(meta.title)
  if present(author-cn){align(center,block(above:5pt,below:9pt,text(font:zh-serif,size:15pt,author-cn)))}
  if listed.len()>0{
   let units-line=listed.map(u=>[#circ(u)#h(.4em)#u]).join("；")
   align(center,block(below:7pt,text(size:13.5pt,top-edge:13.5pt,bottom-edge:0pt,[（#units-line）])))
  }
  field("【摘　要】",structured())
  if meta.keywords_list.len()>0{field("【关键词】",meta.keywords_list.join("　"))}
  if named and present(f("funding")){
   set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   footnote(numbering:_=>[],[#strong[基金项目：]#f("funding")])
  }
 }
 {
  set text(font:latin-serif,lang:"en",size:13.5pt,top-edge:13.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  if present(f("title_en")) or en-a.len()>0{
   block(above:9pt,below:4pt,[
    #if present(f("title_en")){f("title_en")}
    #if en-a.len()>0{" / "+en-a.map(x=>x.name_en).join(", ")}
   ])
  }
  field("Abstract ",structured(en:true))
  if meta.keywords_en_list.len()>0{field("Key words ",meta.keywords_en_list.join(", "))}
  if named and first-en!=none and first-en!=""{field("First-author’s address ",first-en)}
 }
 v(13pt)
 slots.body
 if present(slot("appendix")){{
      let ap-content=slot("appendix")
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
 if slots.at("bibliography",default:none) not in (none,[]){
  H[参考文献]
  {
   set text(size:13.5pt,top-edge:13.5pt,bottom-edge:0pt)
   { {set par(first-line-indent:0pt,leading:5.6pt,spacing:5.6pt,hanging-indent:23pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:23pt,leading:5.6pt,entry-spacing:5.6pt)}}
  }
 }
 if named{
  set text(size:13.5pt,top-edge:13.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  if present(f("corr_bio")){field("通信作者 ",f("corr_bio"))}
  if present(f("first_bio")){field("第一作者 ",f("first_bio"))}
  if present(slot("acknowledgements")){field("致谢：",slot("acknowledgements"))}
 }
}
