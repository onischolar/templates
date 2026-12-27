#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let b=meta.is_blind
  let a=if b {()}else{meta.authors}
  let head=a.at(0,default:(:))
  let name(x)=x.at("name",default:"")
  let g(k)={let x=meta.at(k,default:"");if x==none {""}else{str(x)}}
  let p(k)=if b {""}else{g(k)}
  let ad=if p("unit")!="" {p("unit")}else{head.at("affiliation_list",default:()).map(u=>u.name).join("；")}
  let s(k)=slots.at(k,default:[])
  let safe(x,w)=context {
    let x=if x==none {""}else{str(x)}
    for m in x.matches(regex("[!-~]+|[^!-~]+")){
      let z=m.text
      if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w {text(z)}
      else {
        let run=""
        for c in z.clusters() {
          if run!="" and measure(text(run+c)).width>w {text(run);linebreak();run=c}
          else {run+=c}
        }
        text(run)
      }
    }
  }
  let stroke=.58pt
  let gray=rgb("#f2f2f2")
  let span(n,x)=table.cell(colspan:n,x)
  let row(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let fill(x)=text(font:zh-sans,x)
  let cell(h,x)=table.cell(fill:gray,row(h,fill(x)))
  set document(title:meta.title,author:a.map(name))
  set page(paper:"a4",margin:(left:79.35pt,right:73.7pt,top:104.9pt,bottom:99.2pt),footer:align(center,context text(font:latin-serif,size:9pt,str(here().page()))),footer-descent:46%)
  set text(font:zh-fangsong,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:8pt,spacing:8pt,justify:false)
  block(above:0pt,below:0pt,text(font:zh-sans,size:16pt)[附件1])
  v(28pt)
  align(center,text(size:15pt)[上海电力大学创新创业课程建设项目中期检查报告])
  v(15pt)
  table(columns:(102.05pt,130.4pt,90.7pt,119.05pt),stroke:stroke,align:center+horizon,inset:(x:5.4pt,y:2pt),
   cell(29pt,[课程名称]),safe(meta.title,119pt),cell(29pt,[立项时间]),safe(g("start_date"),108pt),
   cell(29pt,[课程负责人]),safe(name(head),119pt),cell(29pt,[联系电话]),safe(p("telephone"),108pt),
   cell(29pt,[所属学院（部）]),span(3,safe(ad,328pt)),
   cell(29pt,[团队成员]),span(3,for (i,x) in (if a.len()>1 {a.slice(1)}else{()}).enumerate() {if i>0 {[；]};safe(name(x),328pt)}),
  )
  let section(title,hint,k,min,private:false,last:false)={
   if k=="next_steps" {[#metadata(none)<shiep-next>]}
   block(width:100%,inset:(x:5.4pt,y:6.3pt),above:0pt,below:0pt,stroke:stroke,fill:gray,breakable:false,fill(title))
   if k=="next_steps" {context {if locate(<shiep-next>).position().y>=665pt {pagebreak(weak:true)}}}
   block(width:100%,inset:(x:5.4pt,top:4pt,bottom:5.5pt),above:0pt,below:0pt,stroke:stroke,breakable:true,{
    context {
     let data={if not private or not b {s(k)};if last and (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}}
     let content={block(above:0pt,below:0pt,text(font:zh-kai,hint));data}
     let h=measure(block(width:431.4pt,content)).height
     content
     if h < min {v(min - h)}
    }
   })
  }
  section([一、总体建设进展],[填写提示：对照申报书建设方案，简述目前推进情况，100至200字即可。写清当前进度，不要求全部完成。],"body",89pt)
  section([二、已完成建设内容],[填写提示：逐条列出，如教学大纲定稿、完成部分章节课件、收集教学案例、开展集体备课等。],"completed",100pt)
  section([三、存在的主要困难与问题],[填写提示：如实填写，如资源搜集难度、师资时间安排、试讲课安排等；无突出困难可填“暂无”。],"problems",72pt)
  section([四、下一步建设计划],[填写提示：写明到结项前拟开展的主要工作及大致时间安排。],"next_steps",94pt)
  section([五、经费使用情况],[填写提示：已使用经费数额及主要用途；剩余经费数额及后续使用计划。],"funding",66pt,private:true,last:true)
  if not b {
    table(columns:(102.05pt,340.15pt),stroke:stroke,align:center+horizon,inset:(x:5.4pt,y:2pt),
       cell(41.8pt,[承诺]),align(left)[本报告内容真实。课程团队将按申报方案继续推进建设，按期完成结项验收。],
       cell(110.1pt,[课程负责人\ 签字]),
       align(right,pad(right:22pt,{[签字：　　　　];v(16pt);[年　　月　　日]})),
       cell(232.5pt,[学院（部）\ 审核意见]),
       block(height:232.5pt,width:100%,{
        v(104pt)
        align(right,pad(right:33pt,[学院（部）领导签字：]))
        v(24pt)
        align(right,pad(right:61pt,[（部门公章）]))
        v(24pt)
        align(right,pad(right:57pt,[年　　月　　日]))
       }),
    )
  }
}

