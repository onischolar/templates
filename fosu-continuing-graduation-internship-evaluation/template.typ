#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)}else {()}
  let p(k)={
    let v=meta.at(k,default:none)
    if not named or v==none {""}else {str(v)}
  }
  let get(k)=slots.at(k,default:none)
  let at(x,y,v)=place(top+left,dx:x*1pt,dy:y*1pt,v)
  let ln(x,y,w,s:.48pt)=at(x,y,line(length:w*1pt,stroke:s))
  let vl(x,y,h)=at(x,y,line(end:(0pt,h*1pt),stroke:.48pt))
  let frame(top-y,bot-y)={
    ln(84.36,top-y,464.88)
    ln(84.36,bot-y,464.88)
    vl(84.6,top-y,bot-y - top-y)
    vl(549,top-y,bot-y - top-y)
  }
  let tx(x,y,t,size:12pt,font:zh-serif,weight:"regular")=at(x,y - size/1pt,text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,t))
  let col(x,y,w,v)={
    ln(x,y+1.63,w,s:.6pt)
    if v!="" {
      let boxval(t)=block(width:w*1pt,{
        set text(font:zh-serif,size:t,top-edge:t,bottom-edge:0pt)
        set par(leading:2pt,spacing:2pt,justify:false,first-line-indent:0pt)
        align(center,v)
      })
      context {
        let m=measure(boxval(10pt)).height
        let t=if m>24pt {9pt}else {10pt}
        let height=measure(boxval(t)).height
        at(x,y - height/1pt,boxval(t))
      }
    }
  }
  let ys(x,y)=for (i,v) in ([年],[月],[日]).enumerate() {tx(x+i*30,y,v)}
  let date-line(y)={
    for (i,(x,w)) in ((177,35),(225.95,28.05),(267.95,21),(330.95,42),(387,27.95),(429,27.95)).enumerate(){
      let key=("from_year","from_month","from_day","to_year","to_month","to_day").at(i)
      let val=meta.at(key,default:0)
      let valid=val!=none and val==calc.floor(val) and (if calc.rem(i,3)==0 {val>=1000 and val<=9999}else if calc.rem(i,3)==1 {val>=1 and val<=12}else{val>=1 and val<=31})
      col(x,y,w,if named and valid{str(int(val))}else{""})
    }
    for (x,t) in ((212.04,[年]),(254.04,[月]),(288.96,[日----]),(372.96,[年]),(414.96,[月]),(456.96,[日])){tx(x,y,t,size:14pt)}
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:0pt,header:none,footer:none)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:7.92pt,spacing:7.92pt,first-line-indent:0pt,justify:false)
  frame(95.64,766.94)
  tx(172.8,245.45,[佛山大学],size:72pt,font:zh-sans,weight:"bold")
  for (i,c) in ("实","习","鉴","定","表").enumerate() {tx(225.84+39.12*i,393.77,c,size:26pt,font:zh-sans)}
  for (y,labels,vs) in (
    (662.57,([专　　　业],[姓 名],[成 绩]),(p("major"),names.join("、"),"")),
    (693.77,([班　　　级],[学 号],[日 期]),(p("class_name"),p("student_id"),""))
  ) {
    for (i,(x,lx,w)) in ((180.95,111,98.05),(327.95,293.04,84),(453.95,419.04,63)).enumerate() {
      tx(lx,y,labels.at(i),size:14pt)
      col(x,y,w,vs.at(i))
    }
  }
  tx(111,724.97,[实习单位],size:14pt)
  col(180.95,724.97,336,p("placement"))
  tx(114,756.17,[实习时段],size:14pt)
  date-line(756.17)
  box(height:.1pt)
  {
    let s0=<fosu-summary>
    let finish=<fosu-summary-end>
    let signed=<fosu-student-signature>
    set page(margin:(left:90pt,right:51.7pt,top:90.09pt,bottom:114.1pt),background:context {
      let pg=here().page()
      if pg==query(s0).first().location().page() {frame(87.84,756.64)}
      else {frame(72.24,727.84)}
      let mark=query(signed).at(0,default:none)
      if mark!=none and pg==mark.location().page() {
        tx(390,677.45,[实习生签名])
        ln(450,678.8,84,s:.6pt)
        ys(460.8,708.65)
      }
    })
    [#metadata(none)#s0]
    [
      #text(size:14pt,top-edge:14pt)[自我总结与评价（]#text(size:10.5pt,top-edge:10.5pt)[应包括以下内容： ①实习单位、实习岗位基本情况介绍。 ②实习的收获、]#linebreak()
      #text(size:10.5pt,top-edge:10.5pt)[体会，以及在实习中想到的一些可以解决实际问题的构思或建议。 ③自身存在的不足及今后的努力]#linebreak()
      #text(size:10.5pt,top-edge:10.5pt)[方向，对今后实习的建议等。800 字以上]#text(size:14pt,top-edge:14pt)[）：]
    ]
    let b=get("body")
    if b!=none {
      set par(leading:7.95pt,spacing:7.95pt,first-line-indent:(amount:24pt,all:true),justify:true)
      v(7.95pt)
      b
      let bib=slots.at("bib_entries",default:())
      if slots.bibliography not in (none,[],[ ]) {slots.at("bib_manual",default:none);oni-bib-default(entries:bib)}
      get("appendix")
    }
    block(height:85pt,above:0pt,below:0pt,breakable:false,[])
    [#metadata(none)#finish]
    context {
      let last=query(finish).first().location()
      if last.page()==query(s0).first().location().page() {pagebreak(weak:true)}
    }
    [#metadata(none)#signed]
    box(height:.1pt)
  }
  frame(72.24,723.74)
  vl(153,72,651.5)
  ln(152.76,275.54,396.48)
  ln(84.36,536.04,464.88)
  let vert(x,y,s)=for (i,c) in s.clusters().enumerate() {tx(x,y+i*15.6,c,weight:"bold")}
  vert(112.8,246.05,"实习单位评语及鉴定意见")
  vert(112.8,626.45,"备注")
  tx(158.4,84.65,[实习单位指导教师评语：])
  tx(158.4,240.65,[实习分数：])
  ln(218.4,242,30,s:.6pt)
  tx(320.4,240.65,[实习单位指导教师签名：])
  ln(452.4,242,72,s:.6pt)
  ys(458.4,271.85)
  tx(158.4,287.93,[实习单位鉴定意见：])
  tx(362.4,506.33,[实习单位盖章：])
  ys(435.6,533.21)
  box(height:.1pt)
}
