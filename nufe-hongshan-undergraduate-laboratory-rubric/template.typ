#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={

  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
  let m(k,private:false,default:"")={
    let a=meta.at(k,default:none)
    if a==none or a==""{default}else if private and meta.is_blind{""}else{str(a)}
  }
  let s(k)=slots.at(k,default:[])
  let by=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let f=(..zh-sans,..latin-serif).dedup()
  let tx(x,z:12pt,b:false)=text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b{"bold"}else{"regular"},x)
  let yy=m("year_range",default:"20　-20　")
  let tt=m("term",default:"　")
  set document(title:meta.title,author:by)
  set page(paper:"a4",margin:(x:88.4pt,top:72pt,bottom:72pt),header:none,footer:none,numbering:none)
  set text(font:f,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  set heading(numbering:"1.1")
  set math.equation(numbering:"(1)")
  v(5pt)
  block(above:0pt,below:0pt,grid(columns:(1fr,),rows:(26pt,28.6pt,12pt),align:center+top,
    tx([南京财经大学红山学院],z:18pt),
    tx([本科实验课程规范要求和评分标准],z:18pt),
    tx([（#yy 学年第 #tt 学期）])))
  v(6.7pt)
  let row-label(x,h)=grid(columns:(1fr,0pt),align:center+horizon,tx(x,b:true),box(width:0pt,height:h))
  let instructor=if m("instructor",private:true)!=""{m("instructor",private:true)}else{by.join("、")}
  let body={
    s("body")
    if (slots.at("bibliography",default:none) not in (none,[],[ ])){
      block(sticky:true,tx([参考文献],b:true))
      manual-and-structured-bib(slots,mode:"hanging",entries:s("bib_entries"),leading:6pt,entry-spacing:6pt)
    }
    s("appendix")
  }
  let merged(label,data,min-height,flow-label:false)=(
    if flow-label{table.cell(breakable:true,align:center+top,context {
      let height=measure(block(width:323pt,data)).height
      v(if height > min-height - 10pt{13pt}else{(min-height - 12pt)/2})
      label
    })}else{table.cell(breakable:true,align:center+horizon,label)},
    table.cell(colspan:3,breakable:true,align:left+top,inset:(x:5.5pt,y:5pt),
      layout(size=>block(breakable:true,width:100%)[
        #data
        #let need=min-height - 10pt - measure(block(width:size.width,data)).height
        #if need > 0pt {v(need)}
      ])),
  )
  let stack(a,b,d)={set par(leading:d,spacing:d);align(center,tx([#a#linebreak()#b],b:true))}
  let items={
    for i in range(1,5){
      let item=m("score_"+str(i))
      block(above:0pt,below:0pt,breakable:true,[
        #tx([项目 #i：],b:true)#if item!=""{h(.33em);tx(item)}
      ])
      if i < 4 {v(30.2pt)}
    }
  }
  block(above:0pt,below:0pt,table(
    columns:(84.6pt,141.8pt,76.7pt,1fr),stroke:.5pt,inset:(x:5.5pt,y:0pt),align:left+horizon,
    row-label([课程名称],32.2pt),table.cell(colspan:3,tx(meta.title)),
    row-label([班　级],32.4pt),tx(m("class_name",private:true)),row-label([任课教师],32.4pt),tx(instructor),
    ..merged(stack([实验课考核目],[的及意义],34.8pt),m("assessment_aim"),126.6pt),
    ..merged(stack([实验内容],[组成部分],30.2pt),m("components"),125.2pt),
    ..merged(align(center,tx([报告格式],b:true)),body,123.3pt,flow-label:true),
    ..merged(align(center,tx([评分项目],b:true)),pad(top:5pt,items),165.9pt),
  ))
}
