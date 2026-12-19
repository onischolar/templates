#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join("、")
  let get(k)=if blind{""}else{g(k)}
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(top:31.7mm,bottom:25.4mm,x:25.4mm))
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
    place(dx:6mm,dy:1mm,image("wordmark.jpg",width:93.5mm));v(37mm)
    align(center,text([岗位实习报告],size:36pt,weight:"bold"))
    v(23mm)
    set text(size:16pt)
    align(center,block(width:64mm,grid(columns:(26mm,1fr),row-gutter:21pt,align:left+bottom,
      ..((([二级学院],g("college")),([年　　级],g("year")),([专　　业],g("major"))).map(((a,b))=>(a,block(width:100%,align(center,b),stroke:(bottom:.5pt),inset:(bottom:3pt)))).flatten()))))
    v(1fr);align(center,if g("date")!=""{g("date")}else{[年　　　月　　　日]});v(26mm)
  })
  set page(..paper,header:none,footer:none)
  {
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    set text(size:10.5pt)
    table(columns:(23mm,1fr,18mm,1fr,23mm,1fr),stroke:.5pt,inset:5pt,align:center+horizon,
      table.cell(colspan:6,strong[(一) 基本情况]),
      [姓　名],who,[性　别],get("sex"),[出生年月],get("birth_month"),
      [民　族],get("ethnicity"),[专业（班级）],(g("major"),get("class_name")).filter(x=>x!="").join(" / "),[学　号],get("student_id"),
      [家庭地址],get("home_address"),[邮　编],get("postal_code"),[联系电话],get("phone"),
      [政治面貌],get("political_status"),[班内职务],get("class_duty"),[实习单位],get("organization"),
      [实习岗位],table.cell(colspan:2,get("position")),[实习单位经营范围],table.cell(colspan:2,get("business")),
      [指导教师评语],table.cell(colspan:5,rect(height:19mm,stroke:none))
    )
    v(11mm)
    align(center,text([（二）#meta.title],size:16pt,font:ch,weight:"bold"))
    if not blind and (g("major")!="" or who!=""){v(8pt);align(center,text([专业：#g("major")　　 姓名：#who],size:14pt))}
  }
  set heading(numbering:"1.1")
  show heading:h=>context{
    let seq=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    block(sticky:true,width:100%,above:11pt,below:4pt,text(seq+h.body,size:12pt,font:ch))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  for (k,t) in (("organization-overview",[岗位实习单位情况简介]),("placement-work",[岗位实习内容及过程]),("placement-reflection",[岗位实习收获])){
    if has(k){heading(t);s(k)}
  }
  s("body")
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{heading([参考文献],numbering:none);render-bib(s("bibliography"),size:12pt,leading:11pt,entry-spacing:11pt)}
  if has("appendix"){heading([附录],numbering:none);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
