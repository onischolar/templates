#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:8pt,leading:8pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold"))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold")
  let mast={align(center,image("official-tourism-brand.png",width:193.35pt));line(length:100%,stroke:.5pt)}
  set page(paper:"a4",margin:(top:42mm,bottom:23mm,x:31.75mm),numbering:none,header:mast,header-ascent:3%,footer:none)
  set text(font:latin-serif+zh-serif,size:12pt)
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  align(center,text([中山大学旅游学院实习日志],font:zh-sans,size:15pt,weight:"bold"))
  v(28pt)
  let line(t,c,n)=grid(columns:(auto,n),align:left+bottom,
    t,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:1pt),c))
  line([实习单位：],str(field("organization")),102pt)
  v(39pt)
  line([实习地点：],str(field("location")),102pt)
  v(39pt)
  grid(columns:(1.38fr,1fr,1fr),column-gutter:8pt,
    line([实习日期：],str(field("date")),104pt),
    line([星期],str(get("weekday")),55pt),
    line([天气],str(get("weather")),40pt))
  v(49pt)
  let item(t,c,blank)={
    block(sticky:true,below:6pt,b(t))
    c
    if c==[]{v(blank)}
  }
  item([当天实习工作主要内容：],slots.body,118pt)
  item([当天实习工作中的新发现：],slot("discoveries"),134pt)
  item([当天实习工作中具体问题的思考与建议：],slot("suggestions"),101pt)
  pagebreak()
  v(1pt)
  item([对专业学习的启发或相关思考：],slot("reflection"),104pt)
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
  if not blind{
    v(14pt)
    block(width:100%,align(right,{
      if names.len()>0{block(width:250pt,names.join("、"))}
      line([实习生(签名)：],[],96pt)
    }))
  }
}
