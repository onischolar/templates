#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let instructors=if named {meta.authors.map(a=>a.name)}else {()}
  let field(k,priv:false)={
    let v=meta.at(k,default:none)
    if v==none or (priv and not named) {""}else {str(v)}
  }
  let default(k,v)=if field(k)=="" {v}else {field(k)}
  let pro=field("exam_kind")=="专业"
  let book=default("exam_version","A")
  let border=0.48pt
  let form-font=(..latin-serif.slice(0,3),..zh-sans).dedup()
  set document(title:meta.title,author:instructors)
  let tab(k,v,w)=stack(dir:ltr,spacing:2pt,text(k),block(width:w,below:0pt,above:0pt,stack(spacing:0pt,v,line(length:100%,stroke:0.35pt))))
  let seal=context if here().page()==1 {
    let idrow=grid(columns:(108pt,110pt,86pt,130pt,1fr),inset:0pt,
      tab("姓名：",field("student_name",priv:true),76pt),
      tab("学号：",field("student_id",priv:true),78pt),
      tab("年级：",field("student_grade",priv:true),52pt),
      tab("专业：",field("student_major",priv:true),99pt),
      tab("任课教师：",instructors.join("、"),89pt))
    place(top+left,dx:7.5pt,dy:653pt,rotate(-90deg,origin:top+left,block(width:574pt,text(font:form-font,size:10.5pt,idrow))))
    for (y,height) in ((80pt,123pt),(223pt,141pt),(384pt,139pt),(544pt,107pt)) {
      place(top+left,dx:84pt,dy:y,line(angle:90deg,length:height,stroke:(paint:black,thickness:0.45pt,dash:"dotted")))
    }
    for (v,t) in ((205pt,"线"),(367pt,"封"),(526pt,"密")) {
      place(top+left,dx:79.5pt,dy:v,text(font:zh-sans,size:10.5pt,t))
    }
  }
  let footer=context {
    let n=here().page()
    let total=counter(page).final().first() * 2
    let fmt(i)=[本试卷共#total 页第#i 页]
    move(dy:3.2pt,grid(columns:(352pt,58.5pt,352pt),align:center,inset:0pt,
      text(font:form-font,size:9pt,fmt(2 * n - 1)),none,text(font:form-font,size:9pt,fmt(2 * n))))
  }
  set page(width:1031.95pt,height:728.6pt,columns:2,margin:(left:113.4pt,right:42.55pt,top:56.7pt,bottom:77pt),background:seal,header:none,footer:footer,footer-descent:0%)
  set columns(gutter:45.5pt)
  set text(font:form-font,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,justify:false)
  set math.equation(numbering:"(1)")
  show figure.where(kind:image): it=>block(above:7pt,below:7pt,breakable:false,it)
  set heading(numbering:"一、")
  let scorebox=text(font:form-font,size:10.5pt,weight:"regular",table(columns:(42pt,62pt),rows:(23.8pt,23.8pt),inset:0pt,align:center+horizon,stroke:border,[得分],[评卷人],[],[]))
  show heading.where(level:1): it=>{
    block(width:100%,above:12pt,below:12pt,sticky:true,breakable:false,
      grid(columns:(104pt,1fr),column-gutter:6pt,inset:0pt,align:left+horizon,
        scorebox,context text(size:10.5pt,weight:"bold",[#counter(heading).display("一、") #it.body])))
  }
  show heading.where(level:2): it=>block(above:8pt,below:4pt,sticky:true,text(weight:"bold",it.body))
  let title-font=(..latin-serif.slice(0,3),..zh-sans).dedup()
  let compact(x)=align(center,text(font:title-font,weight:"bold",size:16pt,top-edge:16pt,x))
  let year=(default("year_start","20　"),default("year_end","20　"))
  let school=default("school","　　　")
  let grade=default("grade","　　")
  let course=default("course","　　　　　　")
  let major=default("major","　　　")
  let term=default("term","　")
  v(5.9pt)
  compact([河南师范大学#if pro {h(8pt)+school+"学院"} #year.at(0)–#year.at(1) 学年第#term 学期])
  v(5pt)
  compact([#grade 级#if pro {[ #major 专业]}期末考试《#course》#if not pro {[（公修）]} #book 卷])
  v(4pt)
  context {
    let total=query(heading.where(level:1)).len()
    let codes=if total==0 {("一","二","三","四","五")}else {range(1,total + 1).map(j=>numbering("一",j))}
    let sums(rows,last)=table(columns:(37pt,..rows.map(_=>1fr),..if last {(35pt,49pt,49pt)}else {()}),rows:(32pt,31.5pt),stroke:border,inset:0pt,align:center+horizon,
      [题号],..rows,..if last {([总分],[合分人],[复核人])}else {()},[得分],..rows.map(_=>[]),..if last {([],[],[])}else {()})
    let groups=codes.chunks(9)
    for (i,part) in groups.enumerate() {sums(part,i==groups.len() - 1)}
  }
  let b=slots.at("body",default:none)
  b
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 {oni-bib-default(entries:bib)}
  slots.at("appendix",default:none)
}
