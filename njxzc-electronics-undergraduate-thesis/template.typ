#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let f=(..latin-serif,..zh-serif)
  let year=meta.at("graduation_year",default:"2027")
  let paper=(paper:"a4",margin:25mm)
  let pb()=pagebreak(weak:true)
  let t(c,size:12pt,b:false,font:f)=text(c,size:size,weight:if b{"bold"}else{"regular"},font:font)
  let title(c,size:16pt,font:f)=align(center,t(c,size:size,b:true,font:font))
  let hd(c)=align(center,t(c,size:9pt))
  let folio(n)=context align(center,t(counter(page).display(n),size:9pt,font:latin-serif))
  set document(title:meta.title,author:names)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    v(10pt);[分 类 号：#g("classification")];v(25pt)
    [学校代码：11460];v(25pt);[学　　号：#safe("student_id")]
    v(23mm);title([南京晓庄学院本科毕业设计（论文）],size:22pt)
    v(24mm);title(meta.title,size:18pt);v(13pt);title(meta.at("title_en",default:""),font:latin-serif)
    v(9mm)
    align(center,block(width:113mm,grid(columns:(35mm,1fr),column-gutter:3mm,row-gutter:7pt,align:left+bottom,
      ..(([所属学院：],[电子工程学院]),([专业名称：],g("major")),([学生姓名：],names.join("、")),([班　　级：],safe("class_name")),
      ([指导教师：],safe("supervisor")),..(if safe("industry_supervisor")!=""{(([校外教师：],safe("industry_supervisor")),)}else{()}),
      ([起止日期：],g("duration"))).map(((a,b))=>(t(a,size:14pt,b:true),align(center,t(b,size:14pt,b:true)))).flatten())))
    v(13pt);if g("date")!=""{title(g("date"),size:14pt)}
  })
  if not meta.is_blind{
    page(..paper,header:none,footer:none,{
      v(20mm);title([学位论文独创性声明],size:22pt);v(20mm)
      [本人郑重声明：]
      parbreak();[1. 坚持以“求实、创新”的科学精神从事研究工作。]
      parbreak();[2. 本论文是我个人在导师指导下进行的研究工作和取得的研究成果。]
      parbreak();[3. 本论文中除引文外，所有实验、数据和有关材料均是真的。]
      parbreak();[4. 本论文中除引文和致谢的内容外，不包含其他人或其它机构已经发表或撰写过的研究成果。]
      parbreak();[5. 其他同志对本研究所做的贡献均已在论文中作了声明并表示谢意。]
      v(21mm);align(center,[作者签名：　　　　　　　　]);v(9pt);align(center,[日　　期：　　　　　　　　])
    })
  }
  set heading(numbering:"1.1")
  let nodes(c)=if c in (none,[]){()}else if c.func()==[].func(){c.children}else{(c,)}
  if has("abstract") or has("abstract-en") or nodes(s("body")).any(x=>x.func()==heading and x.depth==1){
    set page(..paper,header:hd([摘　要]),footer:folio("I"),numbering:"I",footer-descent:0pt)
    counter(page).update(1)
    if has("abstract"){
      v(13pt);title([摘　要]);v(17pt);s("abstract")
      if meta.keywords_list.len()>0{
        v(10pt);set par(first-line-indent:0pt);[*关键词：*#meta.keywords_list.join("；")]
      }
      pb()
    }
    if has("abstract-en"){
      set page(..paper,header:hd([Abstract]),footer:folio("I"),numbering:"I",footer-descent:0pt)
      v(13pt);title([Abstract],font:latin-serif);v(17pt)
      {set text(font:latin-serif);s("abstract-en")}
      if meta.keywords_en_list.len()>0{
        v(10pt);set par(first-line-indent:0pt);[*Key words:* #meta.keywords_en_list.join("; ")]
      }
      pb()
    }
    if nodes(s("body")).any(x=>x.func()==heading and x.depth==1){
      set page(..paper,header:hd([目　录]),footer:folio("I"),numbering:"I",footer-descent:0pt)
      v(13pt);title([目　录]);v(13pt)
      show outline.entry:set text(font:f,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
      outline(title:none,depth:4,indent:1em);pb()
    }
  }
  set page(..paper,header:hd([南京晓庄学院#year 届本科毕业设计（论文）]),footer:folio("1"),numbering:"1",footer-descent:0pt)
  counter(page).update(1)
  let num(..v)={
    let z=v.pos()
    numbering(if z.len()==1{"1."}else{"1.1"},..z)
  }
  set heading(numbering:num)
  let sty(h)=context{
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.55em)]}
    let sz=(16pt,15pt,14pt).at(h.depth - 1,default:12pt)
    set par(first-line-indent:0pt,leading:sz,spacing:sz,justify:false)
    block(sticky:true,above:sz,below:sz,t(p+h.body,size:sz,b:true))
  }
  show heading:sty
  let seq(n)=context numbering("1-1",calc.max(1,counter(heading).get().first()),n)
  show figure.where(kind:image):set figure(supplement:[图],numbering:seq)
  show figure.where(kind:table):set figure(supplement:[表],numbering:seq)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set text(size:10.5pt,font:f)
  show table.cell:set text(size:10.5pt)
  set math.equation(numbering:n=>[(#seq(n))])
  {
    show heading.where(depth:1):h=>{
      pb();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);sty(h)
    }
    s("body")
  }
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    pb();heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if not meta.is_blind and has("acknowledgements"){pb();heading([致谢],numbering:none);s("acknowledgements")}
  if has("appendix"){pb();heading([附录],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
